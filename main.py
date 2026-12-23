from fastapi import Depends, FastAPI, Header, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from typing import Literal
from collections import defaultdict
import joblib
import json
import numpy as np
import os
import time
import urllib.error
import urllib.request

# ================================
# AgriSmart - Crop Recommendation API
# Run: uvicorn main:app --reload
# Docs: http://localhost:8000/docs
# ================================

app = FastAPI(
    title="AgriSmart API",
    description="ML-powered Crop Recommendation System",
    version="1.0.0"
)

# Allow Flutter app to connect
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# Load ML Models
MODEL_PATH = "crop_model.pkl"
SCALER_PATH = "scaler.pkl"
ENCODER_PATH = "label_encoder.pkl"

model = None
scaler = None
label_encoder = None

@app.on_event("startup")
def load_models():
    global model, scaler, label_encoder
    try:
        model = joblib.load(MODEL_PATH)
        scaler = joblib.load(SCALER_PATH)
        label_encoder = joblib.load(ENCODER_PATH)
        print("✅ ML Models loaded successfully!")
    except FileNotFoundError:
        print("⚠️  Model files not found. Run Jupyter notebook first!")


# ================================
# Request / Response Models
# ================================

class CropInput(BaseModel):
    nitrogen: float = Field(..., ge=0, le=200, description="Nitrogen content (N)")
    phosphorus: float = Field(..., ge=0, le=200, description="Phosphorus content (P)")
    potassium: float = Field(..., ge=0, le=250, description="Potassium content (K)")
    temperature: float = Field(..., ge=0, le=60, description="Temperature in Celsius")
    humidity: float = Field(..., ge=0, le=100, description="Humidity percentage")
    ph: float = Field(..., ge=0, le=14, description="Soil pH level")
    rainfall: float = Field(..., ge=0, le=500, description="Rainfall in mm")

    class Config:
        json_schema_extra = {
            "example": {
                "nitrogen": 90,
                "phosphorus": 42,
                "potassium": 43,
                "temperature": 20.87,
                "humidity": 82.0,
                "ph": 6.5,
                "rainfall": 202.93
            }
        }

class CropRecommendation(BaseModel):
    recommended_crop: str
    confidence: float
    top_3: list
    message: str


# ================================
# API Endpoints
# ================================

@app.get("/")
def root():
    return {
        "app": "AgriSmart",
        "status": "running",
        "message": "Crop Recommendation API is live! 🌾",
        "docs": "/docs"
    }

@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "model_loaded": model is not None,
        "scaler_loaded": scaler is not None
    }

@app.post("/predict", response_model=CropRecommendation)
def predict_crop(data: CropInput):
    if model is None:
        raise HTTPException(
            status_code=503,
            detail="Model not loaded. Run Jupyter notebook first to train and save the model."
        )

    try:
        # Prepare input
        input_data = np.array([[
            data.nitrogen,
            data.phosphorus,
            data.potassium,
            data.temperature,
            data.humidity,
            data.ph,
            data.rainfall
        ]])

        # Scale input
        input_scaled = scaler.transform(input_data)

        # Predict
        prediction = model.predict(input_scaled)
        probabilities = model.predict_proba(input_scaled)[0]

        # Get crop name
        crop_name = label_encoder.inverse_transform(prediction)[0]
        confidence = float(max(probabilities)) * 100

        # Top 3 recommendations
        top3_idx = np.argsort(probabilities)[::-1][:3]
        top3_crops = label_encoder.inverse_transform(top3_idx)
        top3_proba = probabilities[top3_idx]

        top_3 = [
            {"crop": str(crop), "confidence": round(float(prob) * 100, 2)}
            for crop, prob in zip(top3_crops, top3_proba)
        ]

        return CropRecommendation(
            recommended_crop=crop_name,
            confidence=round(confidence, 2),
            top_3=top_3,
            message=f"Based on your soil and weather conditions, {crop_name} is the best crop to grow!"
        )

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.get("/crops")
def get_all_crops():
    """Get list of all crops the model can recommend"""
    if label_encoder is None:
        raise HTTPException(status_code=503, detail="Model not loaded")
    
    crops = label_encoder.classes_.tolist()
    return {
        "total_crops": len(crops),
        "crops": crops
    }


# ================================
# AI: farming chatbot and leaf disease check (Google Gemini)
# Set GEMINI_API_KEY in the server's environment variables, never in the app.
# ================================

GEMINI_API_KEY = os.getenv("GEMINI_API_KEY", "")
GEMINI_MODEL = os.getenv("GEMINI_MODEL", "gemini-3.1-flash-lite")
SUPABASE_URL = os.getenv("SUPABASE_URL", "https://tsuvznzozqcbpozdyloh.supabase.co")
# Publishable key: safe to be public, the app ships with it too
SUPABASE_KEY = os.getenv("SUPABASE_KEY", "sb_publishable_qVfnBtV_dbSkfp4MU-xhZA_7Qy1eZDc")

MAX_REQUESTS = 20  # per user
WINDOW_SECONDS = 600
recent_requests = defaultdict(list)

SAFETY_RULES = (
    "Write plain text with no markdown. Never give pesticide or chemical doses or "
    "mixing instructions: say to follow the product label and ask the local "
    "agriculture department. If you are not sure, say so."
)
CHAT_PROMPT = (
    "You are AgriSmart, a farming assistant for farmers in Pakistan. Answer only "
    "questions about farming, in short and simple words. " + SAFETY_RULES
)
DISEASE_PROMPT = (
    "You look at photos of plant leaves for farmers in Pakistan. Say in short lines: "
    "the plant, the most likely problem or that the leaf looks healthy, how sure you "
    "are (low, medium or high), the signs you see, and what to do next. If the photo "
    "is not a plant or is unclear, say so and ask for a better photo. " + SAFETY_RULES
)
LANGUAGES = {"ur": "Urdu, in Urdu script", "en": "English"}


def current_user(authorization: str = Header("")) -> str:
    """Check the Supabase login so strangers can't use up the AI quota."""
    request = urllib.request.Request(
        f"{SUPABASE_URL}/auth/v1/user",
        headers={"apikey": SUPABASE_KEY, "Authorization": authorization},
    )
    try:
        with urllib.request.urlopen(request, timeout=10) as response:
            user_id = json.load(response)["id"]
    except urllib.error.HTTPError:
        raise HTTPException(status_code=401, detail="Please sign in again")
    except Exception:
        raise HTTPException(status_code=502, detail="Could not check the login")

    now = time.time()
    recent = [t for t in recent_requests[user_id] if now - t < WINDOW_SECONDS]
    if len(recent) >= MAX_REQUESTS:
        raise HTTPException(status_code=429, detail="Too many requests")
    recent_requests[user_id] = recent + [now]
    return user_id


def ask_gemini(prompt: str, language: str, contents: list) -> str:
    if not GEMINI_API_KEY:
        raise HTTPException(status_code=503, detail="GEMINI_API_KEY is not set")
    system = f"{prompt} Answer in {LANGUAGES[language]}."
    request = urllib.request.Request(
        f"https://generativelanguage.googleapis.com/v1beta/models/{GEMINI_MODEL}:generateContent",
        data=json.dumps({
            "system_instruction": {"parts": [{"text": system}]},
            "contents": contents,
        }).encode(),
        headers={"Content-Type": "application/json", "x-goog-api-key": GEMINI_API_KEY},
    )
    try:
        with urllib.request.urlopen(request, timeout=50) as response:
            data = json.load(response)
        parts = data["candidates"][0]["content"]["parts"]
        reply = "".join(p.get("text", "") for p in parts if not p.get("thought")).strip()
    except urllib.error.HTTPError as e:
        print("Gemini error", e.code, e.read()[:500])
        raise HTTPException(status_code=429 if e.code == 429 else 502, detail="AI request failed")
    except Exception as e:
        print("Gemini error", repr(e))
        raise HTTPException(status_code=502, detail="AI request failed")
    if not reply:
        raise HTTPException(status_code=502, detail="AI gave no answer")
    return reply


class ChatMessage(BaseModel):
    role: Literal["user", "model"]
    text: str = Field(..., min_length=1, max_length=8000)


class ChatInput(BaseModel):
    messages: list[ChatMessage] = Field(..., min_length=1, max_length=10)
    language: Literal["en", "ur"] = "en"


class DiseaseInput(BaseModel):
    image: str = Field(..., min_length=1, max_length=7_000_000, description="Base64 image")
    mime_type: Literal["image/jpeg", "image/png", "image/webp"] = "image/jpeg"
    language: Literal["en", "ur"] = "en"


@app.post("/chat")
def chat(data: ChatInput, user: str = Depends(current_user)):
    messages = data.messages
    # Gemini expects the conversation to start with the user
    while messages and messages[0].role != "user":
        messages = messages[1:]
    if not messages:
        raise HTTPException(status_code=422, detail="No question")
    contents = [{"role": m.role, "parts": [{"text": m.text}]} for m in messages]
    return {"reply": ask_gemini(CHAT_PROMPT, data.language, contents)}


@app.post("/disease")
def check_disease(data: DiseaseInput, user: str = Depends(current_user)):
    contents = [{"role": "user", "parts": [
        {"inline_data": {"mime_type": data.mime_type, "data": data.image}},
        {"text": "What is wrong with this plant?"},
    ]}]
    return {"reply": ask_gemini(DISEASE_PROMPT, data.language, contents)}


# ================================
# Run locally
# ================================
if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)

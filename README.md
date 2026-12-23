# AgriSmart

Recommends a crop from soil and climate readings. Flutter app, FastAPI backend, Random Forest model.

## How it works

1. The user signs in (Supabase Auth) and enters nitrogen, phosphorus, potassium, pH, temperature, humidity and rainfall.
2. The app sends the values to the backend's `POST /predict`.
3. The backend returns the best crop, its confidence and the top 3 matches.

The model covers 22 crops. It scored 99.55% on a held-out 20% of the
[Crop Recommendation dataset](https://www.kaggle.com/datasets/atharvaingle/crop-recommendation-dataset) (2,200 rows).

## Features

- Urdu and English
- Reasons for each result, top 3 crops and fertilizer advice
- Live weather and auto-fill (weather data by [Open-Meteo.com](https://open-meteo.com/))
- Works offline: the app falls back to the model in `assets/crop_model.json`
- History with charts, saved on the device
- Farming chatbot and leaf disease check (Google Gemini, through the backend)
- Mandi price trend and profit comparison from prices the farmer enters

## Project layout

| Path | What it is |
| --- | --- |
| `lib/` | Flutter app |
| `main.py` | FastAPI backend |
| `crop_recommendation.ipynb` | Model training |
| `crop_model.pkl`, `scaler.pkl`, `label_encoder.pkl` | Trained model files the backend loads |

## Run the backend

```
pip install -r requirements.txt
uvicorn main:app --reload
```

API docs: http://localhost:8000/docs

The chatbot and leaf check need a Gemini API key from https://aistudio.google.com/apikey.
Set it as the `GEMINI_API_KEY` environment variable on the server. Never put it in the app or in git.

The model files were saved with scikit-learn 1.7.2. If you retrain with another version, update `requirements.txt` to match, then run `python export_model.py`.

## Run the app

```
flutter pub get
flutter run
```

To use a local backend: `flutter run --dart-define=API_URL=http://localhost:8000`

The backend address is `baseUrl` in `lib/services/api_service.dart`.

## Test

```
flutter test
```

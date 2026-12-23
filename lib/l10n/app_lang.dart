import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Current app language. Use [tr] for text, and call [AppLang.watch] at the
/// top of a screen's build() so it redraws when the language changes.
class AppLang {
  static final ValueNotifier<bool> urdu = ValueNotifier<bool>(false);
  static const _prefKey = 'is_urdu';

  static bool get isUrdu => urdu.value;

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      urdu.value = prefs.getBool(_prefKey) ?? false;
    } catch (_) {
      // Storage unavailable: start in English.
    }
  }

  static Future<void> toggle() async {
    urdu.value = !urdu.value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, urdu.value);
    } catch (_) {}
  }

  static void watch(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LangScope>();

  /// Letter spacing breaks the joined letters of Urdu, so it is off there.
  static double spacing(double value) => isUrdu ? 0 : value;

  /// Keeps "60–99" in the right order inside right-to-left text.
  static String ltr(String text) => '\u2066$text\u2069';
}

class LangScope extends InheritedNotifier<ValueNotifier<bool>> {
  const LangScope({super.key, required super.notifier, required super.child});
}

/// Returns the text for [key] in the current language, filling in {name} slots.
String tr(String key, [Map<String, String> args = const {}]) {
  final entry = _strings[key];
  if (entry == null) return key;
  var text = entry[AppLang.isUrdu ? 1 : 0];
  args.forEach((name, value) => text = text.replaceAll('{$name}', value));
  return text;
}

/// Supabase sends its errors in English; translate the common ones.
String authError(String message) {
  final m = message.toLowerCase();
  if (m.contains('invalid login credentials')) return tr('err_login');
  if (m.contains('email not confirmed')) return tr('err_unconfirmed');
  if (m.contains('already registered')) return tr('err_registered');
  if (m.contains('rate limit') || m.contains('security purposes')) {
    return tr('err_rate');
  }
  return message;
}

// key: [English, Urdu]
const Map<String, List<String>> _strings = {
  'tagline': ['Smart Farming, Better Yields', 'جدید کاشتکاری، بہتر پیداوار'],
  'welcome': ['Welcome back 👋', 'خوش آمدید 👋'],
  'signin_sub': ['Sign in to your account', 'اپنے اکاؤنٹ میں سائن اِن کریں'],
  'email': ['Email Address', 'ای میل'],
  'password': ['Password', 'پاس ورڈ'],
  'full_name': ['Full Name', 'پورا نام'],
  'signin': ['Sign In', 'سائن اِن کریں'],
  'signup': ['Sign Up', 'اکاؤنٹ بنائیں'],
  'no_account': ["Don't have an account? ", 'اکاؤنٹ نہیں ہے؟ '],
  'have_account': ['Already have an account? ', 'پہلے سے اکاؤنٹ ہے؟ '],
  'join': ['Join the smart farming revolution', 'جدید کاشتکاری کا حصہ بنیں'],
  'create_title': ['Create Account 🚀', 'نیا اکاؤنٹ 🚀'],
  'create': ['Create Account', 'اکاؤنٹ بنائیں'],
  'fill_details': ['Fill in the details below', 'نیچے اپنی معلومات درج کریں'],
  'email_req': ['Email is required', 'ای میل درج کریں'],
  'email_bad': ['Enter a valid email address', 'درست ای میل درج کریں'],
  'pass_req': ['Password is required', 'پاس ورڈ درج کریں'],
  'pass_short': ['Password must be at least 6 characters', 'پاس ورڈ کم از کم 6 حروف کا ہو'],
  'name_req': ['Please tell us your name', 'اپنا نام درج کریں'],
  'name_short': ['Name is too short', 'نام بہت چھوٹا ہے'],
  'created': ['Account created! Please sign in.', 'اکاؤنٹ بن گیا! اب سائن اِن کریں۔'],
  'signup_fail': ['Signup failed. Try again.', 'اکاؤنٹ نہیں بن سکا۔ دوبارہ کوشش کریں۔'],
  'unexpected': ['Something went wrong. Try again.', 'کچھ غلط ہو گیا۔ دوبارہ کوشش کریں۔'],
  'err_login': ['Wrong email or password', 'ای میل یا پاس ورڈ غلط ہے'],
  'err_unconfirmed': [
    'Verify your email first, using the link we sent you',
    'پہلے ای میل میں بھیجے گئے لنک سے تصدیق کریں'
  ],
  'err_registered': ['This email already has an account', 'اس ای میل پر پہلے سے اکاؤنٹ ہے'],
  'err_rate': ['Too many tries. Wait a little and try again.', 'بہت زیادہ کوششیں ہو گئیں۔ کچھ دیر بعد کوشش کریں۔'],
  'good_day': ['Good day! 👋', 'السلام علیکم! 👋'],
  'logout': ['Log out', 'لاگ آؤٹ'],
  'home_title': ['AI-Powered\nCrop Intelligence', 'آپ کی زمین کے لیے\nبہترین فصل'],
  'crops': ['Crops', 'فصلیں'],
  'accuracy': ['Accuracy', 'درستگی'],
  'powered': ['Powered', 'کی مدد سے'],
  'get_rec': ['Get Crop Recommendation', 'فصل کا مشورہ لیں'],
  'input_title': ['Soil & Climate Data', 'مٹی اور موسم کی معلومات'],
  'input_info': [
    'Fill in your soil & weather details for an accurate AI recommendation.',
    'درست مشورے کے لیے مٹی اور موسم کی معلومات درج کریں۔'
  ],
  'soil': ['Soil Nutrients', 'مٹی کے غذائی اجزاء'],
  'climate': ['Climate Conditions', 'موسمی حالات'],
  'nitrogen': ['Nitrogen', 'نائٹروجن'],
  'phosphorus': ['Phosphorus', 'فاسفورس'],
  'potassium': ['Potassium', 'پوٹاشیم'],
  'ph': ['Soil pH', 'مٹی کی پی ایچ'],
  'temperature': ['Temperature', 'درجہ حرارت'],
  'humidity': ['Humidity', 'نمی'],
  'rainfall': ['Rainfall', 'بارش'],
  'eg': ['e.g. {v}', 'مثلاً {v}'],
  'range': ['Range: {r}', 'حد: {r}'],
  'required': ['This field is required', 'یہ خانہ پُر کریں'],
  'not_number': ['Enter a valid number', 'درست نمبر درج کریں'],
  'out_of_range': ['{f} must be between {min} and {max}', '{f} {min} سے {max} کے درمیان ہونا چاہیے'],
  'analyse': ['Analyse & Recommend', 'مشورہ حاصل کریں'],
  'conn_error': ['Connection error. Try again.', 'رابطہ نہیں ہو سکا۔ دوبارہ کوشش کریں۔'],
  'result_title': ['Your recommendation', 'آپ کے لیے مشورہ'],
  'ai_match': ['AI Match', 'مطابقت'],
  'low_conf': [
    'The match is weak. Check your readings and ask a local agriculture officer before planting.',
    'مطابقت کم ہے۔ اپنی معلومات دوبارہ دیکھیں اور کاشت سے پہلے محکمہ زراعت سے مشورہ کریں۔'
  ],
  'why': ['Why {c}?', '{c} کیوں؟'],
  'why_sub': [
    '{n} of your 7 readings are in the usual range for this crop in our data.',
    'آپ کی 7 میں سے {n} معلومات ہمارے ڈیٹا میں اس فصل کی عام حد کے اندر ہیں۔'
  ],
  'ok': ['Suitable (usual: {r})', 'مناسب ہے (عام حد: {r})'],
  'low': ['Lower than usual ({r})', 'عام حد سے کم ({r})'],
  'high': ['Higher than usual ({r})', 'عام حد سے زیادہ ({r})'],
  'guide': ['🚀 Quick Farming Guide', '🚀 کاشت کی مختصر رہنمائی'],
  'harvest': ['Time to first harvest:', 'پہلی پیداوار تک:'],
  'top3': ['Top 3 Matches', 'تین بہترین فصلیں'],
  'match_n': ['{n}/7 readings suitable', '7 میں سے {n} معلومات مناسب'],
  'again': ['Test Another Field', 'دوسرا کھیت جانچیں'],
  'change_city': ['Change city', 'شہر بدلیں'],
  'search_city': ['Search a city (in English)', 'شہر تلاش کریں (انگریزی میں لکھیں)'],
  'no_city': ['No city found', 'شہر نہیں ملا'],
  'rain90': ['Rain, last 90 days', 'بارش، پچھلے 90 دن'],
  'weather_fail': ['Weather not available. Tap to retry.', 'موسم کی معلومات نہیں ملیں۔ دوبارہ کوشش کریں۔'],
  'autofill': ['Fill from weather: {c}', 'موسم سے خود بھریں: {c}'],
  'autofilled': [
    'Filled: 30-day average temperature and humidity, and total rain of the last 90 days. You can edit them.',
    'پچھلے 30 دن کا اوسط درجہ حرارت اور نمی، اور 90 دن کی کل بارش بھر دی گئی۔ آپ انہیں بدل سکتے ہیں۔'
  ],
  'offline_result': ['📴 Offline result (model on this device)', '📴 آف لائن نتیجہ (اسی فون کے ماڈل سے)'],
  'fert': ['🧴 Fertilizer advice', '🧴 کھاد کا مشورہ'],
  'fert_acre': ['For one acre, in 50 kg bags', 'ایک ایکڑ کے لیے، 50 کلو کی بوریاں'],
  'fert_tree': ['For one mature tree (about 10 years), kg per year', 'ایک بڑے درخت (تقریباً 10 سال) کے لیے، کلو سالانہ'],
  'dap': ['DAP', 'ڈی اے پی'],
  'urea': ['Urea', 'یوریا'],
  'sop': ['SOP (potash)', 'ایس او پی (پوٹاش)'],
  'fert_none': [
    'We have no published dose for this crop. Ask your local agriculture officer for the amounts.',
    'اس فصل کی شائع شدہ مقدار ہمارے پاس نہیں ہے۔ مقدار کے لیے محکمہ زراعت سے پوچھیں۔'
  ],
  'fert_note': [
    'A general guide from published doses for Pakistan. Confirm with a soil test or your agriculture officer before applying.',
    'یہ پاکستان کی شائع شدہ مقداروں پر مبنی عمومی رہنمائی ہے۔ ڈالنے سے پہلے مٹی کے ٹیسٹ یا محکمہ زراعت سے تصدیق کریں۔'
  ],
  'history': ['History', 'پرانے نتائج'],
  'history_empty': ['No results yet', 'ابھی کوئی نتیجہ نہیں'],
  'most_suggested': ['Most suggested crops', 'سب سے زیادہ تجویز کردہ فصلیں'],
  'npk_trend': ['NPK trend (last 15 tests)', 'این پی کے کا رجحان (آخری 15 ٹیسٹ)'],
  'clear': ['Clear history', 'سب نتائج حذف کریں'],
  'clear_ask': ['Delete all saved results?', 'کیا تمام محفوظ نتائج حذف کر دیں؟'],
  'cancel': ['Cancel', 'منسوخ'],
  'delete': ['Delete', 'حذف کریں'],
  'chatbot': ['AI Bot', 'اے آئی بوٹ'],
  'chatbot_sub': ['Ask any farming question', 'کاشتکاری کا کوئی بھی سوال پوچھیں'],
  'scan_leaf': ['Scan a leaf', 'پتے کی تصویر لیں'],
  'scan_leaf_sub': ['Take a photo to find the disease', 'کیمرے سے تصویر لیں، بیماری جانیں'],
  'mandi_sub': ['See price trends and compare profit', 'بھاؤ کا رجحان اور نفع دیکھیں'],
  'chat_intro': ['Ask me anything about farming.', 'کاشتکاری کے بارے میں کوئی بھی سوال پوچھیں۔'],
  'chat_q1': ['When should I irrigate wheat?', 'گندم کو پانی کب دینا چاہیے؟'],
  'chat_q2': ['How do I improve salty soil?', 'کلر والی زمین کیسے بہتر کریں؟'],
  'chat_q3': ['Why are my cotton leaves turning yellow?', 'کپاس کے پتے پیلے کیوں ہو رہے ہیں؟'],
  'chat_hint': ['Type your question', 'اپنا سوال لکھیں'],
  'thinking': ['Thinking...', 'سوچ رہا ہے...'],
  'ai_note': ['AI can be wrong. Confirm important decisions with an expert.', 'اے آئی غلط ہو سکتی ہے۔ اہم فیصلے سے پہلے ماہر سے پوچھیں۔'],
  'ai_off': ['The AI service is not set up yet', 'اے آئی سروس ابھی فعال نہیں ہے'],
  'need_internet': ['Could not reach the server. Check your internet.', 'سرور سے رابطہ نہیں ہو سکا۔ انٹرنیٹ چیک کریں۔'],
  'sign_in_again': ['Please sign in again', 'براہ کرم دوبارہ سائن اِن کریں'],
  'disease': ['Leaf disease check', 'پتے کی بیماری'],
  'disease_intro': [
    'Take a clear, close photo of one sick leaf in daylight.',
    'دن کی روشنی میں ایک بیمار پتے کی صاف اور قریبی تصویر لیں۔'
  ],
  'camera': ['Camera', 'کیمرہ'],
  'gallery': ['Gallery', 'گیلری'],
  'disease_result': ['Result', 'نتیجہ'],
  'photo_fail': ['Could not open the photo', 'تصویر نہیں کھل سکی'],
  'try_again': ['Try again', 'دوبارہ کوشش کریں'],
  'mandi': ['Mandi price & profit', 'منڈی کا بھاؤ اور نفع'],
  'mandi_intro': [
    'Enter prices from your mandi over a few weeks. The app shows the trend, estimates next month and compares profit.',
    'چند ہفتوں تک اپنی منڈی کے بھاؤ درج کریں۔ ایپ رجحان، اگلے مہینے کا اندازہ اور نفع کا موازنہ دکھائے گی۔'
  ],
  'add_price': ['Add a price', 'بھاؤ درج کریں'],
  'price': ['Price per 40 kg (Rs)', 'فی 40 کلو بھاؤ (روپے)'],
  'price_trend': ['price trend', 'بھاؤ کا رجحان'],
  'add': ['Add', 'شامل کریں'],
  'save': ['Save', 'محفوظ کریں'],
  'saved': ['Saved', 'محفوظ ہو گیا'],
  'remove_last': ['Remove latest price', 'آخری بھاؤ ہٹائیں'],
  'need_prices': [
    'Add at least 3 prices over 2 weeks or more to see an estimate.',
    'اندازے کے لیے کم از کم 2 ہفتوں کے 3 بھاؤ درج کریں۔'
  ],
  'forecast': [
    'If this trend continues, about {p} in 30 days. This is an estimate, not a guarantee.',
    'یہی رجحان رہا تو 30 دن بعد تقریباً {p}۔ یہ صرف اندازہ ہے، ضمانت نہیں۔'
  ],
  'profit': ['profit', 'نفع'],
  'yield': ['Yield per acre (40 kg units)', 'فی ایکڑ پیداوار (40 کلو والے من)'],
  'cost': ['Total cost per acre (Rs)', 'فی ایکڑ کل خرچ (روپے)'],
  'compare': ['Profit per acre, highest first', 'فی ایکڑ نفع، زیادہ سے کم'],
  'hub': ['Your Crop Data Hub', 'آپ کی فصل کا ڈیٹا'],
  'soil_temp': ['Soil Temperature', 'مٹی کا درجہ حرارت'],
  'air_temp': ['Air Temperature', 'ہوا کا درجہ حرارت'],
  'ideal': ['Ideal Range: {r}', 'بہترین حد: {r}'],
  'loading': ['Loading...', 'لوڈ ہو رہا ہے...'],
  'tap_retry': ['Not available, retry', 'دستیاب نہیں، دوبارہ دبائیں'],
  'st_ideal': ['✅ Optimal', '✅ بہترین'],
  'st_cool': ['❄️ Cool', '❄️ ٹھنڈا'],
  'st_hot': ['🔥 Hot', '🔥 گرم'],
  'st_low': ['Low', 'کم'],
  'st_high': ['High', 'زیادہ'],
  'st_optimum': ['Optimum', 'بہترین'],
  'status': ['Status', 'حالت'],
  'npk_last': ['NPK in your last test', 'آپ کے پچھلے ٹیسٹ کی این پی کے'],
  'npk_example': ['NPK (example)', 'این پی کے (مثال)'],
  'match_last': ['Your last crop match', 'آپ کی پچھلی تجویز کردہ فصل'],
  'match_example': ['Crop match (example)', 'فصل کی مطابقت (مثال)'],
  'match_for': ['{p} Match for {c}', '{c} کے لیے {p} مطابقت'],
  'farmer': ['Farmer', 'کسان'],
  'history_empty_sub': ['Your past recommendations will appear here', 'آپ کے پچھلے مشورے یہاں نظر آئیں گے'],
  'just_now': ['Just now', 'ابھی'],
  'min_ago': ['{n}m ago', '{n} منٹ پہلے'],
  'hour_ago': ['{n}h ago', '{n} گھنٹے پہلے'],
};
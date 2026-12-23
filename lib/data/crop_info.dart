import '../l10n/app_lang.dart';

/// Order used for every list of seven readings below.
const readingKeys = [
  'nitrogen',
  'phosphorus',
  'potassium',
  'temperature',
  'humidity',
  'ph',
  'rainfall',
];

enum ReadingStatus { ok, low, high }

class ReadingCheck {
  final String key;
  final double value;
  final double min;
  final double max;
  const ReadingCheck(this.key, this.value, this.min, this.max);

  ReadingStatus get status => value < min
      ? ReadingStatus.low
      : value > max
          ? ReadingStatus.high
          : ReadingStatus.ok;

  String get range => AppLang.ltr('${formatNumber(min)}–${formatNumber(max)}');
}

String formatNumber(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

class CropInfo {
  /// Two entries each: [English, Urdu].
  final List<String> names;
  final List<String> durations;
  final List<String> guides;
  final String emoji;

  /// [min, max] per reading, taken from Crop_recommendation.csv.
  final List<List<double>> ranges;

  const CropInfo({
    required this.names,
    required this.emoji,
    required this.durations,
    required this.guides,
    required this.ranges,
  });

  String get name => names[AppLang.isUrdu ? 1 : 0];
  String get duration => durations[AppLang.isUrdu ? 1 : 0];
  String get guide => guides[AppLang.isUrdu ? 1 : 0];

  /// Compares the farmer's readings with this crop's range in the dataset.
  List<ReadingCheck> check(List<double> readings) => [
        for (var i = 0; i < readingKeys.length; i++)
          ReadingCheck(readingKeys[i], readings[i], ranges[i][0], ranges[i][1]),
      ];

  int suitableCount(List<double> readings) =>
      check(readings).where((c) => c.status == ReadingStatus.ok).length;
}

CropInfo? cropInfo(String crop) => _crops[crop.toLowerCase().trim()];

String cropName(String crop) => cropInfo(crop)?.name ?? crop;

Iterable<String> get cropKeys => _crops.keys;

const Map<String, CropInfo> _crops = {
  'apple': CropInfo(
    names: ['Apple', 'سیب'],
    emoji: '🍎',
    durations: ['3–5 years', '3 سے 5 سال'],
    guides: [
      'Plant grafted trees in cool, well-drained land. Prune in winter and water regularly in dry months.',
      'ٹھنڈے علاقے کی اچھی نکاسی والی زمین میں قلمی پودے لگائیں۔ سردیوں میں شاخ تراشی کریں اور خشک مہینوں میں باقاعدہ پانی دیں۔',
    ],
    ranges: [[0, 40], [120, 145], [195, 205], [21, 24], [90, 95], [5.5, 6.5], [100.1, 125]],
  ),
  'banana': CropInfo(
    names: ['Banana', 'کیلا'],
    emoji: '🍌',
    durations: ['9–15 months', '9 سے 15 ماہ'],
    guides: [
      'Plant healthy suckers in rich soil. Water often and protect the plants from strong wind and frost.',
      'زرخیز زمین میں صحت مند پودے لگائیں۔ پانی بار بار دیں اور تیز ہوا اور کہر سے بچائیں۔',
    ],
    ranges: [[80, 120], [70, 95], [45, 55], [25, 30], [75, 85], [5.5, 6.5], [90.1, 119.9]],
  ),
  'blackgram': CropInfo(
    names: ['Black gram', 'ماش'],
    emoji: '🫘',
    durations: ['3–4 months', '3 سے 4 ماہ'],
    guides: [
      'Sow in well-drained loam. Keep weeds down early and do not let water stand.',
      'اچھی نکاسی والی میرا زمین میں بوائی کریں۔ شروع میں جڑی بوٹیاں نکالیں اور پانی کھڑا نہ ہونے دیں۔',
    ],
    ranges: [[20, 60], [55, 80], [15, 25], [25, 35], [60, 70], [6.5, 7.8], [60.4, 75]],
  ),
  'chickpea': CropInfo(
    names: ['Chickpea', 'چنا'],
    emoji: '🫘',
    durations: ['4–6 months', '4 سے 6 ماہ'],
    guides: [
      'A cool-season crop that needs little water. Avoid heavy irrigation and watch for pod borer.',
      'یہ سردیوں کی فصل ہے اور کم پانی مانگتی ہے۔ زیادہ آبپاشی نہ کریں اور ٹاڈ کی سنڈی پر نظر رکھیں۔',
    ],
    ranges: [[20, 60], [55, 80], [75, 85], [17, 21], [14.2, 20], [5.9, 8.9], [65.1, 94.8]],
  ),
  'coconut': CropInfo(
    names: ['Coconut', 'ناریل'],
    emoji: '🥥',
    durations: ['5–8 years', '5 سے 8 سال'],
    guides: [
      'Suits warm, humid coastal areas with sandy loam. Water young palms regularly.',
      'گرم مرطوب ساحلی علاقے اور ریتلی میرا زمین کے لیے موزوں ہے۔ چھوٹے پودوں کو باقاعدہ پانی دیں۔',
    ],
    ranges: [[0, 40], [5, 30], [25, 35], [25, 29.9], [90, 100], [5.5, 6.5], [131, 225.7]],
  ),
  'coffee': CropInfo(
    names: ['Coffee', 'کافی'],
    emoji: '☕',
    durations: ['3–4 years', '3 سے 4 سال'],
    guides: [
      'Grow in partial shade on well-drained, slightly acidic soil. Protect from frost.',
      'ہلکے سائے اور اچھی نکاسی والی قدرے تیزابی زمین میں اگائیں۔ کہر سے بچائیں۔',
    ],
    ranges: [[80, 120], [15, 40], [25, 35], [23, 28], [50, 70], [6, 7.5], [115.1, 199.5]],
  ),
  'cotton': CropInfo(
    names: ['Cotton', 'کپاس'],
    emoji: '☁️',
    durations: ['5–6 months', '5 سے 6 ماہ'],
    guides: [
      'Plant in deep, well-drained soil with full sun. Pick when the bolls burst open.',
      'گہری اور اچھی نکاسی والی زمین میں کھلی دھوپ میں کاشت کریں۔ ٹینڈے کھلنے پر چنائی کریں۔',
    ],
    ranges: [[100, 140], [35, 60], [15, 25], [22, 26], [75, 84.9], [5.8, 8], [60.6, 100]],
  ),
  'grapes': CropInfo(
    names: ['Grapes', 'انگور'],
    emoji: '🍇',
    durations: ['2–3 years', '2 سے 3 سال'],
    guides: [
      'Train the vines on a support and prune every winter. Keep the leaves dry to limit disease.',
      'بیلوں کو سہارا دیں اور ہر سردیوں میں کانٹ چھانٹ کریں۔ بیماری سے بچاؤ کے لیے پتے خشک رکھیں۔',
    ],
    ranges: [[0, 40], [120, 145], [195, 205], [8.8, 42], [80, 84], [5.5, 6.5], [65, 75]],
  ),
  'jute': CropInfo(
    names: ['Jute', 'پٹ سن'],
    emoji: '🌿',
    durations: ['4–5 months', '4 سے 5 ماہ'],
    guides: [
      'Needs warm, humid weather and moist, fertile soil. Cut around flowering for good fibre.',
      'گرم مرطوب موسم اور نم زرخیز زمین چاہیے۔ اچھے ریشے کے لیے پھول آنے کے قریب کاٹیں۔',
    ],
    ranges: [[60, 100], [35, 60], [35, 45], [23, 27], [70.8, 89.9], [6, 7.5], [150.2, 199.9]],
  ),
  'kidneybeans': CropInfo(
    names: ['Kidney beans', 'راجما'],
    emoji: '🫘',
    durations: ['3–4 months', '3 سے 4 ماہ'],
    guides: [
      'Sow in loose, well-drained soil in mild weather. Keep moist during flowering.',
      'معتدل موسم میں نرم اور اچھی نکاسی والی زمین میں بوئیں۔ پھول آنے پر نمی برقرار رکھیں۔',
    ],
    ranges: [[0, 40], [55, 80], [15, 25], [15.3, 25], [18, 25], [5.5, 6], [60.2, 149.8]],
  ),
  'lentil': CropInfo(
    names: ['Lentil', 'مسور'],
    emoji: '🫘',
    durations: ['4–5 months', '4 سے 5 ماہ'],
    guides: [
      'A cool-season crop that needs little water. Harvest when the lower pods turn brown.',
      'یہ سردیوں کی کم پانی والی فصل ہے۔ نچلی پھلیاں بھوری ہونے پر کٹائی کریں۔',
    ],
    ranges: [[0, 40], [55, 80], [15, 25], [18, 30], [60, 70], [5.9, 7.9], [35, 55]],
  ),
  'maize': CropInfo(
    names: ['Maize', 'مکئی'],
    emoji: '🌽',
    durations: ['3–4 months', '3 سے 4 ماہ'],
    guides: [
      'Sow directly in warm, well-drained soil. Water regularly around flowering.',
      'گرم اور اچھی نکاسی والی زمین میں براہ راست بوائی کریں۔ پھول آنے کے دنوں میں باقاعدہ پانی دیں۔',
    ],
    ranges: [[60, 100], [35, 60], [15, 25], [18, 26.6], [55.2, 74.9], [5.5, 7], [60.6, 109.8]],
  ),
  'mango': CropInfo(
    names: ['Mango', 'آم'],
    emoji: '🥭',
    durations: ['3–5 years', '3 سے 5 سال'],
    guides: [
      'Plant grafted trees in deep soil with full sun. Water young trees regularly and protect them from frost.',
      'گہری زمین اور کھلی دھوپ میں قلمی پودے لگائیں۔ چھوٹے پودوں کو باقاعدہ پانی دیں اور کہر سے بچائیں۔',
    ],
    ranges: [[0, 40], [15, 40], [25, 35], [27, 36], [45, 55], [4.5, 7], [89.2, 100.9]],
  ),
  'mothbeans': CropInfo(
    names: ['Moth beans', 'موٹھ'],
    emoji: '🫘',
    durations: ['2–3 months', '2 سے 3 ماہ'],
    guides: [
      'Handles heat and drought well. Sow in light, sandy soil with the first rains.',
      'گرمی اور خشکی برداشت کرتی ہے۔ پہلی بارش کے ساتھ ہلکی ریتلی زمین میں بوئیں۔',
    ],
    ranges: [[0, 40], [35, 60], [15, 25], [24, 32], [40, 65], [3.5, 10], [30.9, 74.5]],
  ),
  'mungbean': CropInfo(
    names: ['Mung bean', 'مونگ'],
    emoji: '🫘',
    durations: ['2–3 months', '2 سے 3 ماہ'],
    guides: [
      'A short summer crop. Water lightly and pick when the pods turn dark.',
      'یہ گرمیوں کی مختصر فصل ہے۔ ہلکا پانی دیں اور پھلیاں سیاہ ہونے پر چنیں۔',
    ],
    ranges: [[0, 40], [35, 60], [15, 25], [27, 30], [80, 90], [6.2, 7.2], [36.1, 59.9]],
  ),
  'muskmelon': CropInfo(
    names: ['Muskmelon', 'خربوزہ'],
    emoji: '🍈',
    durations: ['3–4 months', '3 سے 4 ماہ'],
    guides: [
      'Sow in warm, sandy loam. Cut back on water as the fruit ripens for better sweetness.',
      'گرم ریتلی میرا زمین میں بوئیں۔ مٹھاس کے لیے پھل پکنے پر پانی کم کر دیں۔',
    ],
    ranges: [[80, 120], [5, 30], [45, 55], [27, 30], [90, 95], [6, 6.8], [20.2, 29.9]],
  ),
  'orange': CropInfo(
    names: ['Orange', 'مالٹا'],
    emoji: '🍊',
    durations: ['3–5 years', '3 سے 5 سال'],
    guides: [
      'Plant grafted trees in well-drained soil. Water evenly and do not let water stand at the trunk.',
      'اچھی نکاسی والی زمین میں قلمی پودے لگائیں۔ پانی یکساں دیں اور تنے کے پاس کھڑا نہ ہونے دیں۔',
    ],
    ranges: [[0, 40], [5, 30], [5, 15], [10, 35], [90, 95], [6, 8], [100.1, 119.7]],
  ),
  'papaya': CropInfo(
    names: ['Papaya', 'پپیتا'],
    emoji: '🍈',
    durations: ['8–11 months', '8 سے 11 ماہ'],
    guides: [
      'Plant in warm, frost-free land with very good drainage. Standing water quickly kills the roots.',
      'گرم، کہر سے محفوظ اور بہت اچھی نکاسی والی زمین میں لگائیں۔ کھڑا پانی جڑوں کو جلد ختم کر دیتا ہے۔',
    ],
    ranges: [[31, 70], [46, 70], [45, 55], [23, 43.7], [90, 95], [6.5, 7], [40.3, 248.9]],
  ),
  'pigeonpeas': CropInfo(
    names: ['Pigeon peas', 'ارہر'],
    emoji: '🫘',
    durations: ['5–9 months', '5 سے 9 ماہ'],
    guides: [
      'Deep roots help it stand dry spells. Sow with the rains and weed early.',
      'گہری جڑوں کی وجہ سے خشکی برداشت کرتی ہے۔ بارش کے ساتھ بوئیں اور شروع میں گوڈی کریں۔',
    ],
    ranges: [[0, 40], [55, 80], [15, 25], [18.3, 37], [30.4, 69.7], [4.5, 7.5], [90, 198.9]],
  ),
  'pomegranate': CropInfo(
    names: ['Pomegranate', 'انار'],
    emoji: '🍎',
    durations: ['2–3 years', '2 سے 3 سال'],
    guides: [
      'Suits dry, sunny areas. Water evenly, because uneven watering makes the fruit crack.',
      'خشک اور دھوپ والے علاقے کے لیے موزوں ہے۔ پانی یکساں دیں ورنہ پھل پھٹ جاتا ہے۔',
    ],
    ranges: [[0, 40], [5, 30], [35, 45], [18, 25], [85.1, 95], [5.5, 7.2], [102.5, 112.5]],
  ),
  'rice': CropInfo(
    names: ['Rice', 'چاول'],
    emoji: '🌾',
    durations: ['3–5 months', '3 سے 5 ماہ'],
    guides: [
      'Raise seedlings in a nursery, then transplant into a flooded field. Needs plenty of water and warmth.',
      'پہلے نرسری میں پنیری تیار کریں، پھر پانی والے کھیت میں منتقل کریں۔ زیادہ پانی اور گرمی چاہیے۔',
    ],
    ranges: [[60, 99], [35, 60], [35, 45], [20, 27], [80.1, 85], [5, 7.9], [182.5, 298.6]],
  ),
  'watermelon': CropInfo(
    names: ['Watermelon', 'تربوز'],
    emoji: '🍉',
    durations: ['3–4 months', '3 سے 4 ماہ'],
    guides: [
      'Sow in warm, sandy loam with space for the vines. Reduce water as the fruit ripens.',
      'گرم ریتلی میرا زمین میں بیلوں کے لیے فاصلہ رکھ کر بوئیں۔ پھل پکنے پر پانی کم کریں۔',
    ],
    ranges: [[80, 120], [5, 30], [45, 55], [24, 27], [80, 90], [6, 7], [40.1, 59.8]],
  ),
};

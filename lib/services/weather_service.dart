import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_lang.dart';

class City {
  final String name;
  final String urduName;
  final double lat;
  final double lon;
  const City(this.name, this.urduName, this.lat, this.lon);

  String get label => AppLang.isUrdu ? urduName : name;
}

const defaultCities = [
  City('Lahore', 'لاہور', 31.55, 74.34),
  City('Faisalabad', 'فیصل آباد', 31.42, 73.08),
  City('Multan', 'ملتان', 30.20, 71.47),
  City('Rawalpindi', 'راولپنڈی', 33.60, 73.05),
  City('Gujranwala', 'گوجرانوالہ', 32.16, 74.19),
  City('Sargodha', 'سرگودھا', 32.08, 72.67),
  City('Sahiwal', 'ساہیوال', 30.67, 73.11),
  City('Bahawalpur', 'بہاولپور', 29.40, 71.68),
  City('Rahim Yar Khan', 'رحیم یار خان', 28.42, 70.30),
  City('Dera Ghazi Khan', 'ڈیرہ غازی خان', 30.06, 70.64),
  City('Karachi', 'کراچی', 24.86, 67.01),
  City('Hyderabad', 'حیدرآباد', 25.40, 68.37),
  City('Sukkur', 'سکھر', 27.70, 68.86),
  City('Peshawar', 'پشاور', 34.01, 71.58),
  City('Quetta', 'کوئٹہ', 30.18, 67.00),
];

class Weather {
  final double nowTemp;
  final double nowHumidity;

  /// 6 cm deep; null where the weather model has no soil data.
  final double? soilTemp;

  /// Averages of the last 30 days, and total rain over the last 90 days.
  final double avgTemp;
  final double avgHumidity;
  final double rain90;

  const Weather({
    required this.nowTemp,
    required this.nowHumidity,
    this.soilTemp,
    required this.avgTemp,
    required this.avgHumidity,
    required this.rain90,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final hourly = json['hourly'] as Map<String, dynamic>;
    final current = json['current'] as Map<String, dynamic>;
    final now = DateTime.parse(current['time'] as String);
    final times = (hourly['time'] as List)
        .map((t) => DateTime.parse(t as String))
        .toList();

    double sum(String key, int days, {bool average = false}) {
      final values = hourly[key] as List;
      final from = now.subtract(Duration(days: days));
      var total = 0.0;
      var count = 0;
      for (var i = 0; i < times.length; i++) {
        final v = values[i];
        if (v == null || times[i].isAfter(now) || times[i].isBefore(from)) {
          continue;
        }
        total += (v as num).toDouble();
        count++;
      }
      if (!average) return total;
      if (count == 0) throw const FormatException('No weather data');
      return total / count;
    }

    return Weather(
      nowTemp: (current['temperature_2m'] as num).toDouble(),
      nowHumidity: (current['relative_humidity_2m'] as num).toDouble(),
      soilTemp: (current['soil_temperature_6cm'] as num?)?.toDouble(),
      avgTemp: sum('temperature_2m', 30, average: true),
      avgHumidity: sum('relative_humidity_2m', 30, average: true),
      rain90: sum('precipitation', 90),
    );
  }
}

/// Weather data by Open-Meteo.com (free for non-commercial use, no key).
class WeatherService {
  static final ValueNotifier<City> city = ValueNotifier(defaultCities.first);
  static const _prefKey = 'weather_city';
  static final Map<String, (DateTime, Weather)> _cache = {};

  static Future<void> loadCity() async {
    try {
      final saved =
          (await SharedPreferences.getInstance()).getStringList(_prefKey);
      if (saved != null) {
        city.value = City(saved[0], saved[1], double.parse(saved[2]),
            double.parse(saved[3]));
      }
    } catch (_) {
      // Keep the default city.
    }
  }

  static Future<void> setCity(City c) async {
    city.value = c;
    try {
      await (await SharedPreferences.getInstance())
          .setStringList(_prefKey, [c.name, c.urduName, '${c.lat}', '${c.lon}']);
    } catch (_) {}
  }

  static Future<Weather> fetch(City c) async {
    final key = '${c.lat},${c.lon}';
    final cached = _cache[key];
    if (cached != null &&
        DateTime.now().difference(cached.$1) < const Duration(minutes: 15)) {
      return cached.$2;
    }
    final response = await http
        .get(Uri.https('api.open-meteo.com', '/v1/forecast', {
          'latitude': '${c.lat}',
          'longitude': '${c.lon}',
          'current':
              'temperature_2m,relative_humidity_2m,soil_temperature_6cm',
          'hourly': 'temperature_2m,relative_humidity_2m,precipitation',
          'past_days': '90',
          'forecast_days': '1',
          'timezone': 'auto',
        }))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) throw Exception(response.body);
    final weather = Weather.fromJson(jsonDecode(response.body));
    _cache[key] = (DateTime.now(), weather);
    return weather;
  }

  static Future<List<City>> search(String name) async {
    final response = await http
        .get(Uri.https('geocoding-api.open-meteo.com', '/v1/search',
            {'name': name, 'count': '8', 'language': 'en'}))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) throw Exception(response.body);
    final results = (jsonDecode(response.body)['results'] as List?) ?? [];
    return [
      for (final r in results)
        () {
          final label = [r['name'], r['admin1'], r['country']]
              .whereType<String>()
              .join(', ');
          return City(label, label, (r['latitude'] as num).toDouble(),
              (r['longitude'] as num).toDouble());
        }(),
    ];
  }
}
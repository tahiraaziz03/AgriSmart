import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/crop_result.dart';
import '../models/mandi.dart';

class HistoryEntry {
  final DateTime date;
  final List<double> readings;
  final CropResult result;
  const HistoryEntry(this.date, this.readings, this.result);

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
        DateTime.parse(json['date'] as String),
        (json['readings'] as List).map((v) => (v as num).toDouble()).toList(),
        CropResult.fromJson(json['result'] as Map<String, dynamic>),
      );

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'readings': readings,
        'result': result.toJson(),
      };
}

/// Saves history and mandi prices on this device, separately for each user.
class LocalStore {
  static const _maxHistory = 200;

  // Not per user: the login screen shows it before anyone signs in
  static const _lastKey = 'last_result';

  static String _key(String name) =>
      '${name}_${Supabase.instance.client.auth.currentUser?.id ?? 'guest'}';

  static Future<List<HistoryEntry>> history() async {
    final prefs = await SharedPreferences.getInstance();
    return [
      for (final text in prefs.getStringList(_key('history')) ?? <String>[])
        HistoryEntry.fromJson(jsonDecode(text) as Map<String, dynamic>),
    ];
  }

  /// Newest last.
  static Future<void> addHistory(HistoryEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastKey, jsonEncode(entry.toJson()));
    final all = [
      ...prefs.getStringList(_key('history')) ?? <String>[],
      jsonEncode(entry.toJson()),
    ];
    await prefs.setStringList(_key('history'),
        all.length > _maxHistory ? all.sublist(all.length - _maxHistory) : all);
  }

  static Future<HistoryEntry?> lastResult() async {
    try {
      final text = (await SharedPreferences.getInstance()).getString(_lastKey);
      if (text == null) return null;
      return HistoryEntry.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key('history'));
    await prefs.remove(_lastKey);
  }

  static Future<Map<String, MandiCrop>> mandi() async {
    final text =
        (await SharedPreferences.getInstance()).getString(_key('mandi'));
    if (text == null) return {};
    return (jsonDecode(text) as Map<String, dynamic>).map((crop, v) =>
        MapEntry(crop, MandiCrop.fromJson(v as Map<String, dynamic>)));
  }

  static Future<void> saveMandi(Map<String, MandiCrop> crops) async =>
      (await SharedPreferences.getInstance())
          .setString(_key('mandi'), jsonEncode(crops));
}
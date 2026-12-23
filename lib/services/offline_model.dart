import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import '../models/crop_result.dart';

/// Runs the trained Random Forest on the phone, without internet.
/// assets/crop_model.json is made by export_model.py from the .pkl files.
class OfflineModel {
  final Map<String, dynamic> _data;
  OfflineModel(this._data);

  static OfflineModel? _instance;

  static Future<OfflineModel> load() async => _instance ??= OfflineModel(
      jsonDecode(await rootBundle.loadString('assets/crop_model.json'))
          as Map<String, dynamic>);

  /// [readings] in the order of readingKeys.
  CropResult predict(List<double> readings) {
    final mean = _data['mean'] as List;
    final scale = _data['scale'] as List;
    final classes = (_data['classes'] as List).cast<String>();
    final trees = _data['trees'] as List;

    // scikit-learn compares 32-bit inputs with the thresholds
    final x = Float32List(readings.length);
    for (var i = 0; i < readings.length; i++) {
      x[i] = (readings[i] - (mean[i] as num)) / (scale[i] as num);
    }

    final scores = List<double>.filled(classes.length, 0);
    for (final tree in trees) {
      // Branch: [feature, threshold, left, right]. Leaf: [class, share, ...]
      final branches = tree['b'] as List;
      final leaves = tree['l'] as List;
      var node = tree['r'] as int;
      while (node >= 0) {
        final b = branches[node] as List;
        node = (x[b[0] as int] <= (b[1] as num) ? b[2] : b[3]) as int;
      }
      final leaf = leaves[-node - 1] as List;
      for (var i = 0; i < leaf.length; i += 2) {
        scores[leaf[i] as int] += (leaf[i + 1] as num).toDouble();
      }
    }

    final order = List<int>.generate(classes.length, (i) => i)
      ..sort((a, b) => scores[b].compareTo(scores[a]));
    final top = [
      for (final i in order.take(3))
        TopCrop(crop: classes[i], confidence: scores[i] / trees.length * 100),
    ];
    return CropResult(
      recommendedCrop: top.first.crop,
      confidence: top.first.confidence,
      top3: top,
      message: '',
      offline: true,
    );
  }
}

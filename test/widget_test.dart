import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:agrismart/data/crop_info.dart';
import 'package:agrismart/data/fertilizer.dart';
import 'package:agrismart/models/crop_result.dart';
import 'package:agrismart/models/mandi.dart';
import 'package:agrismart/services/offline_model.dart';

void main() {
  test('CropResult parses the API response', () {
    final result = CropResult.fromJson({
      'recommended_crop': 'rice',
      'confidence': 94, // whole numbers can arrive as int
      'top_3': [
        {'crop': 'rice', 'confidence': 94},
        {'crop': 'jute', 'confidence': 5.5},
      ],
      'message': 'ok',
    });

    expect(result.recommendedCrop, 'rice');
    expect(result.confidence, 94.0);
    expect(result.top3.length, 2);
    expect(result.top3[1].crop, 'jute');
    expect(result.top3[1].confidence, 5.5);
  });

  test('Readings are compared with the crop range', () {
    final rice = cropInfo('rice')!;
    expect(rice.suitableCount([90, 42, 43, 20.9, 82, 6.5, 202.9]), 7);

    final checks = rice.check([10, 42, 43, 20.9, 82, 6.5, 400]);
    expect(checks.first.status, ReadingStatus.low);
    expect(checks.last.status, ReadingStatus.high);
  });

  test('Offline model gives the same answer as the server', () {
    final data = jsonDecode(File('assets/crop_model.json').readAsStringSync());
    final result = OfflineModel(data as Map<String, dynamic>)
        .predict([90, 42, 43, 20.87974371, 82.00274423, 6.502985292, 202.9355362]);
    expect(result.recommendedCrop, 'rice');
    expect(result.confidence, closeTo(94.12, 0.01));
  });

  test('Cotton fertilizer matches the published bags for medium soil', () {
    final checks =
        cropInfo('cotton')!.check([120, 45, 20, 24, 80, 7, 80]);
    final plan = fertilizerPlan('cotton', checks)!;
    expect([plan.dap, plan.urea, plan.sop], [1.5, 3.25, 1.5]);
  });

  test('Mandi forecast follows the trend', () {
    final start = DateTime.utc(2026, 1, 1);
    final crop = MandiCrop(
      prices: [
        for (var i = 0; i < 3; i++)
          PriceEntry(start.add(Duration(days: 10 * i)), 1000 + 100.0 * i),
      ],
      yieldPerAcre: 10,
      costPerAcre: 5000,
    );
    expect(crop.forecast, closeTo(1500, 0.01));
    expect(crop.profitPerAcre, closeTo(10000, 0.1));
  });
}

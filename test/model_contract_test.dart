import 'dart:convert';

import 'package:estateval_pk/models/valuation.dart';
import 'package:flutter_test/flutter_test.dart';

/// A real answer from server/app.py (POST /predict for a 10 marla house in
/// DHA Phase 6, Lahore, 4 bed / 3 bath). If the server's response format
/// changes, this test shows it before the app does.
const _serverAnswer = r'''{"price": 55878257.81177901, "low": 49427818.85162457, "high": 62328696.771933444, "confidence": 0.9418818164061307, "pricePerMarla": 5587825.781177901, "areaAvgPerMarla": 6036410.207700102, "modelName": "EstateVal RF (synthetic data)"}''';

void main() {
  test('the app can read what the model server returns', () {
    final r = PredictionResult.fromJson(jsonDecode(_serverAnswer) as Map<String, dynamic>);
    expect(r.price, greaterThan(r.low));
    expect(r.high, greaterThan(r.price));
    expect(r.confidence, inInclusiveRange(0, 1));
    expect(r.pricePerMarla, closeTo(r.price / 10, 1));
    expect(r.areaAvgPerMarla, greaterThan(0));
    expect(r.modelName, contains('synthetic'));
    expect(r.isPlaceholder, isFalse);
  });
}

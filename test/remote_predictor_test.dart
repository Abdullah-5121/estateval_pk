import 'dart:convert';

import 'package:estateval_pk/models/property.dart';
import 'package:estateval_pk/services/predictor_service.dart';
import 'package:estateval_pk/services/remote_predictor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _input = PropertyInput(
  city: 'Lahore',
  area: 'DHA Phase 6',
  type: 'House',
  bedrooms: 4,
  bathrooms: 3,
  size: 1,
  unit: AreaUnit.kanal,
);

const _apiAnswer = {
  'price': 48500000,
  'low': 43650000,
  'high': 53350000,
  'confidence': 0.87,
  'pricePerMarla': 2425000,
  'areaAvgPerMarla': 2300000,
  'modelName': 'rf-v1',
};

void main() {
  test('sends the PropertyInput contract and parses the answer', () async {
    late http.Request seen;
    final client = MockClient((req) async {
      seen = req;
      return http.Response(jsonEncode(_apiAnswer), 200);
    });
    final p = RemotePricePredictor('https://api.example.com/', client: client);

    final r = await p.predict(_input);

    expect(seen.url.toString(), 'https://api.example.com/predict');
    final body = jsonDecode(seen.body) as Map<String, dynamic>;
    expect(body['city'], 'Lahore');
    expect(body['marla'], 20);
    expect(r.price, 48500000);
    expect(r.modelName, 'rf-v1');
    expect(r.isPlaceholder, isFalse);
  });

  test('a non-200 answer throws', () async {
    final client = MockClient((_) async => http.Response('boom', 500));
    final p = RemotePricePredictor('https://api.example.com', client: client);
    expect(p.predict(_input), throwsException);
  });

  test('fallback predictor uses the placeholder when the API fails', () async {
    final client = MockClient((_) async => throw Exception('offline'));
    final p = FallbackPricePredictor(
      RemotePricePredictor('https://api.example.com', client: client),
      MockPricePredictor(),
    );
    final r = await p.predict(_input);
    expect(r.isPlaceholder, isTrue);
    expect(r.price, greaterThan(0));
  });

  test('fallback predictor keeps the real answer when the API works', () async {
    final client = MockClient((_) async => http.Response(jsonEncode(_apiAnswer), 200));
    final p = FallbackPricePredictor(
      RemotePricePredictor('https://api.example.com', client: client),
      MockPricePredictor(),
    );
    expect((await p.predict(_input)).isPlaceholder, isFalse);
  });

  test('warmUp calls /health and never throws', () async {
    late Uri seen;
    final ok = MockClient((req) async {
      seen = req.url;
      return http.Response('{"status":"ok"}', 200);
    });
    await RemotePricePredictor('https://api.example.com/', client: ok).warmUp();
    expect(seen.toString(), 'https://api.example.com/health');

    final bad = MockClient((_) async => throw Exception('offline'));
    await RemotePricePredictor('https://api.example.com', client: bad).warmUp();
  });
}

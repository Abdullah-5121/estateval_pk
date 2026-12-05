import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/property.dart';
import '../models/valuation.dart';
import 'predictor_service.dart';

/// Calls the model API (see server/app.py) with `PropertyInput.toJson()` and
/// reads the answer with `PredictionResult.fromJson()`.
class RemotePricePredictor implements PricePredictor {
  RemotePricePredictor(
    String baseUrl, {
    http.Client? client,
    this.timeout = const Duration(seconds: 75),
  })  : baseUrl = baseUrl.trim().replaceAll(RegExp(r'/+$'), ''),
        _client = client ?? http.Client();

  final String baseUrl;
  final Duration timeout;
  final http.Client _client;

  @override
  String get name => 'EstateVal model';

  /// Wakes a sleeping free-tier server (the first request can take about a minute).
  /// Fire and forget: errors are ignored, the next prediction simply falls back.
  Future<void> warmUp() async {
    try {
      await _client.get(Uri.parse('$baseUrl/health')).timeout(const Duration(seconds: 90));
    } catch (_) {}
  }

  @override
  Future<PredictionResult> predict(PropertyInput input) async {
    final res = await _client
        .post(
          Uri.parse('$baseUrl/predict'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode(input.toJson()),
        )
        .timeout(timeout);
    if (res.statusCode != 200) {
      throw Exception('Model API returned ${res.statusCode}');
    }
    return PredictionResult.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }
}

/// Tries [primary]; if it fails (offline, timeout, server error) the user
/// still gets the [fallback] estimate, which is flagged `isPlaceholder`.
class FallbackPricePredictor implements PricePredictor {
  FallbackPricePredictor(this.primary, this.fallback);

  final PricePredictor primary;
  final PricePredictor fallback;

  @override
  String get name => primary.name;

  @override
  Future<PredictionResult> predict(PropertyInput input) async {
    try {
      return await primary.predict(input);
    } catch (_) {
      return fallback.predict(input);
    }
  }
}

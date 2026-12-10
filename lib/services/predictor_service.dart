import 'dart:math' as math;

import '../data/constants.dart';
import '../models/property.dart';
import '../models/valuation.dart';

/// ===================================================================
///  MODEL INTEGRATION POINT
///  The whole app talks to the ML model ONLY through this interface.
///  To integrate your real model later:
///    1. Create a class that `implements PricePredictor`
///       (e.g. RemotePricePredictor calling your FastAPI / Flask
///       endpoint, or an on-device TFLite/ONNX predictor).
///    2. In lib/state/app_state.dart change the default
///       `MockPricePredictor()` to your new class.
///  No screen needs to change. See docs/MODEL_INTEGRATION.md.
/// ===================================================================
abstract class PricePredictor {
  String get name;
  Future<PredictionResult> predict(PropertyInput input);
}

/// The hosted model could not be reached (offline, server asleep or an error), so the app has
/// no real estimate to show. Screens turn this into "connect to the internet".
class ModelOfflineException implements Exception {
  const ModelOfflineException();
  @override
  String toString() => 'ModelOfflineException';
}

/// Demo estimator so the app is fully usable before the real model exists.
/// NOT a trained model - results are illustrative only.
class MockPricePredictor implements PricePredictor {
  @override
  String get name => 'Placeholder estimator (demo)';

  @override
  Future<PredictionResult> predict(PropertyInput i) async => estimate(i);

  /// Same estimate without waiting. The Home listings use this so each card gets its
  /// Fair / Below / Above badge instantly and without calling the model server.
  PredictionResult estimate(PropertyInput i) {
    final rate = kAreaRate[i.city]?[i.area] ?? 2000000.0;
    final typeF = kTypeFactor[i.type] ?? 1.0;
    final marla = i.marla;
    final rooms = i.type == 'Plot' ? 1.0 : 1 + 0.04 * (i.bedrooms - 3) + 0.02 * (i.bathrooms - 3);
    final sizeF = math.pow(marla / 10, -0.06).toDouble();
    final raw = rate * marla * typeF * rooms * sizeF;
    final price = (raw / 100000).round() * 100000.0;
    return PredictionResult(
      price: price,
      low: price * 0.9,
      high: price * 1.1,
      confidence: 0.85,
      pricePerMarla: price / marla,
      areaAvgPerMarla: rate,
      modelName: name,
      isPlaceholder: true,
    );
  }
}

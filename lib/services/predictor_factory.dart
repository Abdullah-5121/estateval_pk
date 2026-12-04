import '../config/app_config.dart';
import 'predictor_service.dart';
import 'remote_predictor.dart';

/// The only place that decides which model the app uses.
PricePredictor createPredictor() {
  if (!AppConfig.hasApi) return MockPricePredictor();
  return FallbackPricePredictor(
    RemotePricePredictor(AppConfig.apiBaseUrl),
    MockPricePredictor(),
  );
}

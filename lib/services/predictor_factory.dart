import 'dart:async';

import '../config/app_config.dart';
import 'predictor_service.dart';
import 'remote_predictor.dart';

/// The only place that decides which model the app uses.
PricePredictor createPredictor() {
  if (!AppConfig.hasApi) return MockPricePredictor();
  final remote = RemotePricePredictor(AppConfig.apiBaseUrl);
  unawaited(remote.warmUp()); // wake the hosted server while the splash screen is showing
  return FallbackPricePredictor(remote, MockPricePredictor());
}

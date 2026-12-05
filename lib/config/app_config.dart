/// Build-time configuration.
///
/// The model API address is NOT hard-coded. Pass it when running or building:
///   flutter run --dart-define=API_BASE_URL=https://your-api.example.com
///   flutter build apk --release --dart-define=API_BASE_URL=https://your-api.example.com
/// Without it the app keeps using the placeholder estimator.
class AppConfig {
  AppConfig._();

 static const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://estateval-pk.onrender.com',
);

  static bool get hasApi => apiBaseUrl.trim().isNotEmpty;
}

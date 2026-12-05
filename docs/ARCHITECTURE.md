# Architecture

## Layers
```
screens/  ->  state/app_state.dart  ->  services/PricePredictor  ->  (demo estimator | model API)
   |                 |
 widgets/        shared_preferences (local storage)
```
- **Screens** only read state through `provider` (`context.watch`, `context.select`, `context.read`).
- **AppState** (`ChangeNotifier`) owns auth, settings, saved listings and the valuation history, and saves them
  with `shared_preferences` so they survive restarts.
- **PricePredictor** is the single model entry point. Screens never know which model is behind it.
- **Models** (`PropertyInput`, `PredictionResult`, `ValuationRecord`, `Listing`) are plain Dart classes with JSON.
  `PropertyInput.toJson()` is the request sent to the model API and `PredictionResult.fromJson()` reads the answer.

## Navigation
Splash -> Onboarding (first run) -> Login / Signup -> `MainShell` with four tabs:
Home, Valuate, Insights, Profile. Detail, Result, Compare, History, Saved and Settings are pushed on top.

## Model selection
`createPredictor()` returns the demo estimator unless the app is started with `--dart-define=API_BASE_URL=...`,
in which case it returns `FallbackPricePredictor(RemotePricePredictor, MockPricePredictor)`.

## Theme
Colours come from the Figma file (`AppColors`), text uses Inter via `google_fonts`, and the light/dark mode is
stored in `AppState.themeMode`.

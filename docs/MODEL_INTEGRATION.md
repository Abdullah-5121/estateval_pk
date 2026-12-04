# Plugging in the real ML model (Week 7)

The whole app talks to the model through one interface:
`lib/services/predictor_service.dart -> PricePredictor`.

| Class | File | Used when |
|-------|------|-----------|
| `MockPricePredictor` | `predictor_service.dart` | No API configured (default) - clearly labelled demo numbers |
| `RemotePricePredictor` | `remote_predictor.dart` | Calls `POST {API_BASE_URL}/predict` |
| `FallbackPricePredictor` | `remote_predictor.dart` | Wraps Remote; if the call fails the demo estimate is shown instead |

`lib/services/predictor_factory.dart -> createPredictor()` picks one, and `main.dart` hands it to `AppState`.
No screen needed to change.

## Switching on the real model
1. Train and run the server (see `server/README.md`).
2. Run the app with the API address:
   `flutter run --dart-define=API_BASE_URL=https://your-api.example.com`
3. Release build: `flutter build apk --release --dart-define=API_BASE_URL=https://your-api.example.com`

## Checklist
- Cities, areas and types in your dataset must match `lib/data/constants.dart` exactly.
- Replace `kAreaRate` (placeholder rates) and the Insights sample series with aggregates from your dataset.
- Replace `lib/data/sample_listings.dart` with real listings if you have them.
- Real results have `isPlaceholder == false`, so the "Demo estimate" notes disappear automatically.
- The Android release build needs the INTERNET permission (see README step 4).

## On-device alternative
Convert the model to ONNX / TFLite and implement `PricePredictor.predict` locally,
then return it from `createPredictor()`.

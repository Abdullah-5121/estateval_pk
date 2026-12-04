# EstateVal PK model server

Small FastAPI service that the Flutter app calls at `POST /predict`.

## 1. Train (needs your dataset)
```bash
cd server
python -m venv .venv
.venv\Scripts\activate          # Windows   (macOS/Linux: source .venv/bin/activate)
pip install -r requirements.txt
python train_model.py path/to/dataset.csv   # writes model.joblib
```
CSV columns: `city, area, type, bedrooms, bathrooms, marla, price` (price in PKR,
size converted to marla, spellings identical to `lib/data/constants.dart`).
The script prints MAE, R2 and the median relative error on a held-out 20% split.

## 2. Run
```bash
uvicorn app:app --host 0.0.0.0 --port 8000
```
Check `http://localhost:8000/health`, or the interactive docs at `/docs`.

## 3. Point the app at it
```bash
flutter run --dart-define=API_BASE_URL=http://<your-pc-ip>:8000
```
Plain `http://` only works while testing: Android 9+ blocks it in release builds
unless you add a network security config. Deploy over HTTPS for the final APK.
If the API is unreachable the app falls back to the placeholder estimator and
labels the result as a demo estimate.

## Request / response
Request = `PropertyInput.toJson()`, response = `PredictionResult.fromJson()`:
```json
{ "city": "Lahore", "area": "DHA Phase 6", "type": "House",
  "bedrooms": 4, "bathrooms": 3, "size": 10, "unit": "marla", "marla": 10.0 }
```
```json
{ "price": 48500000, "low": 43650000, "high": 53350000, "confidence": 0.87,
  "pricePerMarla": 4850000, "areaAvgPerMarla": 4570000, "modelName": "rf-v1" }
```
`low`/`high` come from the 80th percentile of the model's relative error on held-out data,
and `confidence` is `1 - median relative error`. They are simple heuristics, not statistical guarantees.

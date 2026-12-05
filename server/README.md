# EstateVal PK model server

Small FastAPI service that the Flutter app calls at `POST /predict`.

## Quick start
```bash
cd server
python -m venv .venv
.venv\Scripts\activate          # Windows   (macOS/Linux: source .venv/bin/activate)
pip install -r requirements.txt
uvicorn app:app --host 0.0.0.0 --port 8000
```
On the first start it trains a model from `data/synthetic_properties.csv` and saves `model.joblib` (about 5 seconds).
Check `http://localhost:8000/health`, or the interactive docs at `/docs`.
Connecting a phone and deploying: see `../docs/HOSTING.md`.

## Files
| File | Purpose |
|------|---------|
| `generate_dataset.py` | Builds the synthetic dataset and `lib/data/constants.dart` from one price table |
| `data/synthetic_properties.csv` | Generated training data (6,080 rows) |
| `data/area_rates.json` | The price table in JSON, with the basis of each figure |
| `train_model.py` | Trains the model; prints MAE, R2 and the median relative error |
| `app.py` | The API (`/health`, `/predict`) |
| `Dockerfile` | Template for hosting |

## Retrain
```bash
python generate_dataset.py --write-dart ../lib/data/constants.dart   # only if you changed the price table
python train_model.py                                                 # or: python train_model.py my_real_data.csv
```
Your own CSV needs the columns `city, area, type, bedrooms, bathrooms, marla, price` with the same spellings as
`lib/data/constants.dart`. Delete `model.joblib` or re-run `train_model.py` after changing the data.

## Request / response
Request = `PropertyInput.toJson()`, response = `PredictionResult.fromJson()`:
```json
{ "city": "Lahore", "area": "DHA Phase 6", "type": "House",
  "bedrooms": 4, "bathrooms": 3, "size": 10, "unit": "marla", "marla": 10.0 }
```
```json
{ "price": 55878258, "low": 49427819, "high": 62328697, "confidence": 0.94,
  "pricePerMarla": 5587826, "areaAvgPerMarla": 6036410, "modelName": "EstateVal RF (synthetic data)" }
```
`low`/`high` use the 80th percentile of the model's relative error on held-out data, and `confidence` is
`1 - median relative error`. These are simple heuristics, not statistical guarantees. Because the training data is
synthetic (see `../docs/DATA_SOURCES.md`) the error figures only describe how well the model reproduces the generator.

# Running the model server and connecting the phone

The server trains itself on first start from `server/data/synthetic_properties.csv` (about 5 seconds), so no model
file is needed in Git.

## A. Quick local test (same Wi-Fi)
1. Install Python 3.10+ and run in a terminal:
```bash
cd server
python -m venv .venv
.venv\Scripts\activate            # macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
uvicorn app:app --host 0.0.0.0 --port 8000
```
2. Open `http://localhost:8000/health` in the PC browser: it should show `"status":"ok"` and the model name.
   `http://localhost:8000/docs` lets you try `/predict`.
3. Find the PC's Wi-Fi address (`ipconfig`, the IPv4 address, e.g. `192.168.1.20`). Allow Python through the
   Windows firewall if asked. The phone must be on the same Wi-Fi.
4. Android blocks plain `http://` by default, even in debug builds. For this local test only, in
   `android/app/src/main/AndroidManifest.xml` add the attribute to the `<application ...>` tag:
```xml
android:usesCleartextTraffic="true"
```
   Remove it again before the final release, or deploy over HTTPS (section B).
5. Run the app with the address:
```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000
```
6. Check: run a valuation. The Result screen's footer should say `Model: EstateVal RF (synthetic data)` and there
   should be no "Demo estimate" note. Stop the server and run another one: you get a demo estimate again (fallback).

## B. Deploy over HTTPS on Render (for the final APK)
Render's Free web service needs no payment card. Facts from Render's docs: it goes to sleep after 15 minutes without
requests, waking up takes about one minute, and the free instance hours are 750 per month. The disk is not kept
between restarts - that is fine here because the model is trained while the Docker image is built.

1. Push the `server/` folder (with `Dockerfile`, `requirements.txt`, `data/synthetic_properties.csv`) to GitHub.
2. https://render.com -> sign up with GitHub -> **New +** -> **Web Service** -> choose the `estateval_pk` repo.
3. Settings: **Language: Docker**, **Root Directory: `server`**, **Instance type: Free**, branch `main`.
   (The Dockerfile starts uvicorn on `$PORT`, which Render sets. Do not add a start command.)
4. **Create Web Service** and wait for the build (a few minutes). Watch the log: it prints the MAE / R2 lines from
   `train_model.py`, then `Uvicorn running`.
5. Open `https://<your-service>.onrender.com/health` - it must show the model name. `/docs` lets you try `/predict`.
6. Build the app with that address:
   `flutter build apk --release --dart-define=API_BASE_URL=https://<your-service>.onrender.com`
7. Remove `android:usesCleartextTraffic="true"` from `AndroidManifest.xml` (https does not need it).

**Sleeping server:** the app wakes the server when it starts (it calls `/health`) and waits up to 75 seconds for a
valuation, so the first estimate after a long pause is slow but still comes from the model. If it takes longer, the
app shows the demo estimate. Before a presentation open the `/health` URL once.
(The Dockerfile and these steps have not been run by the author of this template; adjust the settings if Render
shows an error in the build log.)

## Check that it works from the command line
```bash
curl -X POST http://localhost:8000/predict -H "Content-Type: application/json" ^
  -d "{\"city\":\"Lahore\",\"area\":\"DHA Phase 6\",\"type\":\"House\",\"bedrooms\":4,\"bathrooms\":3,\"size\":10,\"unit\":\"marla\",\"marla\":10}"
```
(On macOS/Linux replace `^` with `\` and use single quotes around the JSON.)

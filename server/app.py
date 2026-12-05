"""EstateVal PK model API.

Run:  uvicorn app:app --host 0.0.0.0 --port 8000
Env:  MODEL_PATH (default model.joblib next to this file)

If the model file does not exist yet, the server trains one from
data/synthetic_properties.csv when it starts (takes a few seconds).
"""
import os

import joblib
import pandas as pd
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

import train_model

HERE = os.path.dirname(os.path.abspath(__file__))
MODEL_PATH = os.environ.get("MODEL_PATH", os.path.join(HERE, "model.joblib"))

app = FastAPI(title="EstateVal PK model API")


def _load_or_train():
    if os.path.exists(MODEL_PATH):
        return joblib.load(MODEL_PATH)
    if os.path.exists(train_model.DEFAULT_CSV):
        print(f"{MODEL_PATH} not found - training from {train_model.DEFAULT_CSV}")
        return train_model.train(train_model.DEFAULT_CSV, MODEL_PATH, verbose=False)
    raise RuntimeError(f"No model at {MODEL_PATH} and no dataset to train from.")


ARTIFACT = _load_or_train()


class PropertyIn(BaseModel):
    """Same fields as PropertyInput.toJson() in the Flutter app."""

    city: str
    area: str
    type: str
    bedrooms: int
    bathrooms: int
    size: float
    unit: str
    marla: float


@app.get("/health")
def health():
    m = ARTIFACT.get("metrics", {})
    return {"status": "ok", "model": ARTIFACT["model_name"], "rows_train": m.get("rows_train")}


@app.post("/predict")
def predict(p: PropertyIn):
    if p.marla <= 0:
        raise HTTPException(422, "marla must be positive")
    # Plots have no rooms; the app may still send the form's default values.
    beds, baths = (0, 0) if p.type == "Plot" else (p.bedrooms, p.bathrooms)
    row = pd.DataFrame([{
        "city": p.city, "area": p.area, "type": p.type,
        "bedrooms": beds, "bathrooms": baths, "marla": p.marla,
    }])
    price = float(ARTIFACT["pipeline"].predict(row)[0])
    pct = ARTIFACT["range_pct"]
    per_marla = price / p.marla
    area_avg = ARTIFACT["area_avg_per_marla"].get(f"{p.city}|{p.area}|{p.type}", per_marla)
    return {
        "price": price,
        "low": price * (1 - pct),
        "high": price * (1 + pct),
        "confidence": ARTIFACT["confidence"],
        "pricePerMarla": per_marla,
        "areaAvgPerMarla": area_avg,
        "modelName": ARTIFACT["model_name"],
    }

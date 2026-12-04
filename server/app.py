"""EstateVal PK model API.

Run:  uvicorn app:app --host 0.0.0.0 --port 8000
Env:  MODEL_PATH (default model.joblib)
"""
import os

import joblib
import pandas as pd
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

MODEL_PATH = os.environ.get("MODEL_PATH", "model.joblib")

app = FastAPI(title="EstateVal PK model API")
_artifact = None


def artifact():
    global _artifact
    if _artifact is None:
        if not os.path.exists(MODEL_PATH):
            raise HTTPException(503, f"Model file not found: {MODEL_PATH}. Run train_model.py first.")
        _artifact = joblib.load(MODEL_PATH)
    return _artifact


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
    return {"status": "ok", "model_loaded": os.path.exists(MODEL_PATH)}


@app.post("/predict")
def predict(p: PropertyIn):
    if p.marla <= 0:
        raise HTTPException(422, "marla must be positive")
    art = artifact()
    row = pd.DataFrame([{
        "city": p.city, "area": p.area, "type": p.type,
        "bedrooms": p.bedrooms, "bathrooms": p.bathrooms, "marla": p.marla,
    }])
    price = float(art["pipeline"].predict(row)[0])
    pct = art["range_pct"]
    per_marla = price / p.marla
    area_avg = art["area_avg_per_marla"].get(f"{p.city}|{p.area}|{p.type}", per_marla)
    return {
        "price": price,
        "low": price * (1 - pct),
        "high": price * (1 + pct),
        "confidence": art["confidence"],
        "pricePerMarla": per_marla,
        "areaAvgPerMarla": area_avg,
        "modelName": art["model_name"],
    }

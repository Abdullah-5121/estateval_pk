"""Train the EstateVal price model.

Usage:
    python train_model.py [dataset.csv] [model.joblib]

Defaults: data/synthetic_properties.csv -> model.joblib

The CSV needs these columns (names must match exactly):
    city, area, type, bedrooms, bathrooms, marla, price
`price` is the price in PKR; `marla` is the size converted to marla (1 kanal = 20 marla).
Use the same spelling of cities / areas / types as the app (see lib/data/constants.dart).
"""
import os
import sys

import joblib
import numpy as np
import pandas as pd
from sklearn.compose import ColumnTransformer, TransformedTargetRegressor
from sklearn.ensemble import RandomForestRegressor
from sklearn.metrics import mean_absolute_error, r2_score
from sklearn.model_selection import train_test_split
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder

CATEGORICAL = ["city", "area", "type"]
NUMERIC = ["bedrooms", "bathrooms", "marla"]
REQUIRED = CATEGORICAL + NUMERIC + ["price"]
MODEL_NAME = "EstateVal RF (synthetic data)"

HERE = os.path.dirname(os.path.abspath(__file__))
DEFAULT_CSV = os.path.join(HERE, "data", "synthetic_properties.csv")
DEFAULT_MODEL = os.path.join(HERE, "model.joblib")


def train(csv_path=DEFAULT_CSV, out_path=DEFAULT_MODEL, verbose=True):
    df = pd.read_csv(csv_path)
    missing = [c for c in REQUIRED if c not in df.columns]
    if missing:
        raise SystemExit(f"Dataset is missing columns: {missing}")
    df = df[REQUIRED].dropna()
    df = df[(df["price"] > 0) & (df["marla"] > 0)]
    if len(df) < 50:
        raise SystemExit(f"Only {len(df)} usable rows - need more data to train.")

    X, y = df[CATEGORICAL + NUMERIC], df["price"].astype(float)
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

    pre = ColumnTransformer(
        [("cat", OneHotEncoder(handle_unknown="ignore"), CATEGORICAL)],
        remainder="passthrough",
    )
    # Prices span orders of magnitude, so learn log(price).
    reg = TransformedTargetRegressor(
        regressor=RandomForestRegressor(
            n_estimators=150, min_samples_leaf=3, random_state=42, n_jobs=-1
        ),
        func=np.log1p,
        inverse_func=np.expm1,
    )
    pipe = Pipeline([("pre", pre), ("model", reg)])
    pipe.fit(X_train, y_train)

    pred = pipe.predict(X_test)
    rel_err = np.abs(pred - y_test.values) / y_test.values
    metrics = {
        "rows_train": int(len(X_train)),
        "rows_test": int(len(X_test)),
        "mae_pkr": float(mean_absolute_error(y_test, pred)),
        "r2": float(r2_score(y_test, pred)),
        "median_rel_error": float(np.median(rel_err)),
    }
    if verbose:
        print(f"rows: train={metrics['rows_train']} test={metrics['rows_test']}")
        print(f"MAE: PKR {metrics['mae_pkr']:,.0f}")
        print(f"R2 : {metrics['r2']:.3f}")
        print(f"median relative error: {metrics['median_rel_error']:.1%}")

    # Average price per marla by area and type, for the "vs area average" bar in the app.
    ppm = (df["price"] / df["marla"]).groupby([df["city"], df["area"], df["type"]]).mean()
    area_avg = {f"{c}|{a}|{t}": float(v) for (c, a, t), v in ppm.items()}

    artifact = {
        "pipeline": pipe,
        # 80th percentile of the relative error on held-out data -> +/- range
        "range_pct": float(np.quantile(rel_err, 0.8)),
        "confidence": float(np.clip(1 - np.median(rel_err), 0.5, 0.99)),
        "area_avg_per_marla": area_avg,
        "model_name": MODEL_NAME,
        "metrics": metrics,
    }
    joblib.dump(artifact, out_path, compress=3)
    if verbose:
        print(f"saved {out_path} ({os.path.getsize(out_path) / 1e6:.1f} MB)")
    return artifact


if __name__ == "__main__":
    csv = sys.argv[1] if len(sys.argv) > 1 else DEFAULT_CSV
    out = sys.argv[2] if len(sys.argv) > 2 else DEFAULT_MODEL
    train(csv, out)

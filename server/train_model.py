"""Train the EstateVal price model.

Usage:
    python train_model.py path/to/dataset.csv [model.joblib]

The CSV needs these columns (names must match exactly):
    city, area, type, bedrooms, bathrooms, marla, price
`price` is the sale price in PKR; `marla` is the size converted to marla
(1 kanal = 20 marla). Use the same spelling of cities / areas / types as the
app (see lib/data/constants.dart).
"""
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


def main() -> None:
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    csv_path = sys.argv[1]
    out_path = sys.argv[2] if len(sys.argv) > 2 else "model.joblib"

    df = pd.read_csv(csv_path)
    missing = [c for c in REQUIRED if c not in df.columns]
    if missing:
        sys.exit(f"Dataset is missing columns: {missing}")
    df = df[REQUIRED].dropna()
    df = df[(df["price"] > 0) & (df["marla"] > 0)]
    if len(df) < 50:
        sys.exit(f"Only {len(df)} usable rows - need more data to train.")

    X, y = df[CATEGORICAL + NUMERIC], df["price"].astype(float)
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

    pre = ColumnTransformer(
        [("cat", OneHotEncoder(handle_unknown="ignore"), CATEGORICAL)],
        remainder="passthrough",
    )
    # Prices span orders of magnitude, so learn log(price).
    reg = TransformedTargetRegressor(
        regressor=RandomForestRegressor(n_estimators=300, random_state=42, n_jobs=-1),
        func=np.log1p,
        inverse_func=np.expm1,
    )
    pipe = Pipeline([("pre", pre), ("model", reg)])
    pipe.fit(X_train, y_train)

    pred = pipe.predict(X_test)
    rel_err = np.abs(pred - y_test.values) / y_test.values
    print(f"rows: train={len(X_train)} test={len(X_test)}")
    print(f"MAE: PKR {mean_absolute_error(y_test, pred):,.0f}")
    print(f"R2 : {r2_score(y_test, pred):.3f}")
    print(f"median relative error: {np.median(rel_err):.1%}")

    # Average price per marla by area, used for the "vs area average" bar in the app.
    # Keyed by city|area|type so a flat is not compared with a plot.
    ppm = (df["price"] / df["marla"]).groupby([df["city"], df["area"], df["type"]]).mean()
    area_avg = {f"{c}|{a}|{t}": float(v) for (c, a, t), v in ppm.items()}

    artifact = {
        "pipeline": pipe,
        # 80th percentile of the relative error on held-out data -> +/- range
        "range_pct": float(np.quantile(rel_err, 0.8)),
        "confidence": float(np.clip(1 - np.median(rel_err), 0.5, 0.99)),
        "area_avg_per_marla": area_avg,
        "model_name": "rf-v1",
    }
    joblib.dump(artifact, out_path)
    print(f"saved {out_path}")


if __name__ == "__main__":
    main()

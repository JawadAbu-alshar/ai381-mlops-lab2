import json
import os
import time
from pathlib import Path
from typing import Literal

import joblib
import pandas as pd
from fastapi import FastAPI, Request, Response
from prometheus_client import (
    CONTENT_TYPE_LATEST,
    Counter,
    Histogram,
    generate_latest,
)
from pydantic import AliasChoices, BaseModel, Field

ROOT = Path(__file__).resolve().parents[2]
MODEL_PATH = ROOT / "model.joblib"
METADATA_PATH = ROOT / "metadata.json"

model = joblib.load(MODEL_PATH)
metadata = json.loads(METADATA_PATH.read_text()) if METADATA_PATH.exists() else {}

# Lab 5: GitOps automatic rollout demonstration
app = FastAPI(title="AI381 Lab 5 Churn API")

HTTP_REQUESTS = Counter(
    "http_requests_total",
    "Total HTTP requests",
    ["path", "status"],
)
HTTP_REQUESTS.labels(path="/predict", status="200")
HTTP_REQUESTS.labels(path="/predict", status="500")

HTTP_DURATION = Histogram(
    "http_request_duration_seconds",
    "HTTP request duration in seconds",
    ["path"],
)

PREDICTION_PROBABILITY = Histogram(
    "churn_prediction_probability",
    "Distribution of churn prediction probabilities",
    buckets=(0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0),
)


@app.middleware("http")
async def collect_metrics(request: Request, call_next):
    start = time.perf_counter()
    status = 500

    try:
        response = await call_next(request)
        status = response.status_code
        return response
    finally:
        route = request.scope.get("route")
        path = getattr(route, "path", "unknown")

        HTTP_REQUESTS.labels(
            path=path,
            status=str(status),
        ).inc()

        HTTP_DURATION.labels(path=path).observe(
            time.perf_counter() - start
        )


class CustomerInput(BaseModel):
    tenure_months: int = Field(ge=0)
    monthly_fee: float = Field(
        ge=0,
        validation_alias=AliasChoices("monthly_fee", "monthly_charges"),
    )
    contract: Literal["month-to-month", "one-year", "two-year"]
    internet_service: Literal["fiber", "none", "dsl"]
    support_calls: int = Field(ge=0)


@app.get("/health")
def health():
    return {
        "status": "ok",
        "model_version": os.getenv("GIT_SHA", metadata.get("model_version", "unknown"))[:7],
        "mlflow_run_id": metadata.get("mlflow_run_id", "unknown"),
    }


@app.post("/predict")
def predict(customer: CustomerInput):
    X = pd.DataFrame([customer.model_dump()])
    probability = float(model.predict_proba(X)[0, 1])

    PREDICTION_PROBABILITY.observe(probability)

    return {"churn_probability": round(probability, 3)}


@app.get("/metrics")
def metrics():
    return Response(
        content=generate_latest(),
        media_type=CONTENT_TYPE_LATEST,
    )

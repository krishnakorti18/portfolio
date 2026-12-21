"""Train and evaluate a baseline churn classifier on synthetic data.

Independent portfolio practice project by Krishna Korti.
"""
from __future__ import annotations

import json
from pathlib import Path

import joblib
import pandas as pd
from sklearn.compose import ColumnTransformer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import (
    accuracy_score,
    classification_report,
    confusion_matrix,
    roc_auc_score,
)
from sklearn.model_selection import train_test_split
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder, StandardScaler

from generate_data import main as generate_synthetic_data


def main() -> None:
    project_dir = Path(__file__).resolve().parent
    data_path = project_dir / "data" / "customer_churn.csv"

    if not data_path.exists():
        generate_synthetic_data()

    data = pd.read_csv(data_path)
    target = "churn"
    id_column = "customer_id"

    if target not in data.columns:
        raise ValueError(f"Required target column '{target}' was not found.")
    if data[target].nunique() != 2:
        raise ValueError("The churn target must contain both binary classes.")

    X = data.drop(columns=[target, id_column])
    y = data[target].astype(int)

    numeric_features = [
        "tenure_months",
        "monthly_charges",
        "total_charges",
        "support_tickets",
    ]
    categorical_features = [
        "contract_type",
        "internet_service",
        "payment_method",
        "paperless_billing",
    ]

    missing = set(numeric_features + categorical_features) - set(X.columns)
    if missing:
        raise ValueError(f"Dataset is missing expected features: {sorted(missing)}")

    preprocessing = ColumnTransformer(
        transformers=[
            ("numeric", StandardScaler(), numeric_features),
            (
                "categorical",
                OneHotEncoder(handle_unknown="ignore"),
                categorical_features,
            ),
        ]
    )

    pipeline = Pipeline(
        steps=[
            ("preprocess", preprocessing),
            (
                "model",
                LogisticRegression(
                    max_iter=1000,
                    class_weight="balanced",
                    random_state=42,
                ),
            ),
        ]
    )

    X_train, X_test, y_train, y_test = train_test_split(
        X,
        y,
        test_size=0.20,
        random_state=42,
        stratify=y,
    )

    pipeline.fit(X_train, y_train)
    predictions = pipeline.predict(X_test)
    probabilities = pipeline.predict_proba(X_test)[:, 1]

    metrics = {
        "rows": int(len(data)),
        "train_rows": int(len(X_train)),
        "test_rows": int(len(X_test)),
        "synthetic_churn_rate": float(y.mean()),
        "accuracy": float(accuracy_score(y_test, predictions)),
        "roc_auc": float(roc_auc_score(y_test, probabilities)),
        "classification_report": classification_report(
            y_test, predictions, output_dict=True, zero_division=0
        ),
        "confusion_matrix": confusion_matrix(y_test, predictions).tolist(),
    }

    models_dir = project_dir / "models"
    reports_dir = project_dir / "reports"
    models_dir.mkdir(exist_ok=True)
    reports_dir.mkdir(exist_ok=True)

    joblib.dump(pipeline, models_dir / "churn_pipeline.joblib")
    with (reports_dir / "model_metrics.json").open("w", encoding="utf-8") as file:
        json.dump(metrics, file, indent=2)

    print(f"Rows: {metrics['rows']:,}")
    print(f"Synthetic churn rate: {metrics['synthetic_churn_rate']:.1%}")
    print(f"Test accuracy: {metrics['accuracy']:.3f}")
    print(f"Test ROC-AUC: {metrics['roc_auc']:.3f}")
    print("Confusion matrix [[TN, FP], [FN, TP]]:")
    print(metrics["confusion_matrix"])
    print(f"Saved model and metrics under: {project_dir}")


if __name__ == "__main__":
    main()

"""Generate a reproducible synthetic customer churn dataset.

Independent portfolio practice project by Krishna Korti.
All records and labels are simulated; no real customer data is used.
"""
from pathlib import Path

import numpy as np
import pandas as pd


def main() -> None:
    rng = np.random.default_rng(42)
    row_count = 1500

    tenure = rng.integers(1, 73, size=row_count)
    monthly_charges = np.clip(rng.normal(74, 23, size=row_count), 18, 125).round(2)
    contract_type = rng.choice(
        ["Month-to-month", "One year", "Two year"],
        size=row_count,
        p=[0.55, 0.28, 0.17],
    )
    support_tickets = rng.poisson(1.7, size=row_count)
    internet_service = rng.choice(
        ["DSL", "Fiber optic", "None"], size=row_count, p=[0.34, 0.48, 0.18]
    )
    payment_method = rng.choice(
        ["Electronic check", "Credit card", "Bank transfer", "Direct debit"],
        size=row_count,
        p=[0.38, 0.22, 0.20, 0.20],
    )
    paperless_billing = rng.choice(["Yes", "No"], size=row_count, p=[0.72, 0.28])

    # Churn probability is simulated from plausible patterns solely to create
    # a teachable classification exercise.
    logit = (
        -2.15
        + (tenure < 6) * 0.95
        + (monthly_charges > 95) * 0.35
        + (contract_type == "Month-to-month") * 1.10
        - (contract_type == "Two year") * 1.05
        + support_tickets * 0.28
        + (internet_service == "Fiber optic") * 0.28
        + (payment_method == "Electronic check") * 0.38
        + (paperless_billing == "Yes") * 0.12
    )
    churn_probability = 1 / (1 + np.exp(-logit))
    churn = rng.binomial(1, churn_probability)

    total_charges = np.maximum(
        0, monthly_charges * tenure + rng.normal(0, 80, size=row_count)
    ).round(2)

    frame = pd.DataFrame(
        {
            "customer_id": [f"C{i:05d}" for i in range(1, row_count + 1)],
            "tenure_months": tenure,
            "monthly_charges": monthly_charges,
            "total_charges": total_charges,
            "contract_type": contract_type,
            "support_tickets": support_tickets,
            "internet_service": internet_service,
            "payment_method": payment_method,
            "paperless_billing": paperless_billing,
            "churn": churn,
        }
    )

    output_dir = Path(__file__).resolve().parent / "data"
    output_dir.mkdir(parents=True, exist_ok=True)
    output_path = output_dir / "customer_churn.csv"
    frame.to_csv(output_path, index=False)
    print(f"Created {len(frame):,} synthetic rows: {output_path}")
    print(f"Synthetic churn rate: {frame['churn'].mean():.1%}")


if __name__ == "__main__":
    main()

"""Generate synthetic monthly budgets and expense transactions.

Independent practice project by Krishna Korti.
All amounts are fictional demonstration data, not personal financial records.
"""
from pathlib import Path
import numpy as np
import pandas as pd


def main() -> None:
    rng = np.random.default_rng(20261225)
    categories = {
        "Rent": (15000, 18000),
        "Groceries": (7000, 10000),
        "Utilities": (1800, 3200),
        "Transport": (2500, 4500),
        "Dining": (1800, 4000),
        "Entertainment": (1000, 3000),
        "Shopping": (2000, 5000),
        "Education": (1000, 3500),
    }
    months = pd.date_range("2025-01-01", "2025-12-01", freq="MS")

    budget_rows = []
    transaction_rows = []
    transaction_number = 1

    for month in months:
        for category, (low, high) in categories.items():
            monthly_budget = float(rng.uniform(low, high))
            budget_rows.append({
                "budget_month": month.strftime("%Y-%m-%d"),
                "category": category,
                "budget_amount": round(monthly_budget, 2),
            })

            # Each category gets multiple transactions; actual spend fluctuates
            # around its planned budget to create both under/over-budget examples.
            actual_total = monthly_budget * float(rng.uniform(0.72, 1.32))
            split_count = int(rng.integers(3, 11))
            weights = rng.dirichlet(np.ones(split_count))
            split_amounts = (actual_total * weights).round(2)
            split_amounts[-1] = round(actual_total - split_amounts[:-1].sum(), 2)

            for amount in split_amounts:
                day = int(rng.integers(1, (month + pd.offsets.MonthEnd(0)).day + 1))
                date = month + pd.Timedelta(days=day - 1)
                transaction_rows.append({
                    "transaction_id": f"TXN{transaction_number:07d}",
                    "transaction_date": date.strftime("%Y-%m-%d"),
                    "category": category,
                    "description": f"Synthetic {category} expense",
                    "payment_method": str(rng.choice(["UPI", "Card", "Cash", "Bank Transfer"])),
                    "amount_inr": round(float(amount), 2),
                })
                transaction_number += 1

    out_dir = Path(__file__).resolve().parent / "data"
    out_dir.mkdir(parents=True, exist_ok=True)
    budgets_path = out_dir / "monthly_budgets.csv"
    transactions_path = out_dir / "expense_transactions.csv"
    pd.DataFrame(budget_rows).to_csv(budgets_path, index=False)
    pd.DataFrame(transaction_rows).to_csv(transactions_path, index=False)

    print(f"Created {len(budget_rows):,} category-month budgets: {budgets_path}")
    print(f"Created {len(transaction_rows):,} synthetic expense transactions: {transactions_path}")


if __name__ == "__main__":
    main()

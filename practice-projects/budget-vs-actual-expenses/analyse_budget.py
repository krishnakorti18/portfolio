"""Compare synthetic budget amounts with actual expense transactions."""
from pathlib import Path
import pandas as pd


def main() -> None:
    project_dir = Path(__file__).resolve().parent
    data_dir = project_dir / "data"
    budget_path = data_dir / "monthly_budgets.csv"
    transactions_path = data_dir / "expense_transactions.csv"

    if not budget_path.exists() or not transactions_path.exists():
        raise FileNotFoundError("Run generate_data.py first to create both CSV files.")

    budgets = pd.read_csv(budget_path, parse_dates=["budget_month"])
    transactions = pd.read_csv(transactions_path, parse_dates=["transaction_date"])
    transactions["budget_month"] = transactions["transaction_date"].dt.to_period("M").dt.to_timestamp()

    actuals = transactions.groupby(
        ["budget_month", "category"], as_index=False
    ).agg(actual_expense=("amount_inr", "sum"))

    comparison = budgets.merge(actuals, on=["budget_month", "category"], how="left")
    comparison["actual_expense"] = comparison["actual_expense"].fillna(0)
    comparison["variance_inr"] = comparison["actual_expense"] - comparison["budget_amount"]
    comparison["variance_pct"] = (
        100 * comparison["variance_inr"] / comparison["budget_amount"]
    ).round(2)
    comparison["budget_status"] = comparison["variance_inr"].apply(
        lambda value: "Over Budget" if value > 0 else "Within Budget"
    )

    reports_dir = project_dir / "reports"
    reports_dir.mkdir(exist_ok=True)
    comparison.to_csv(reports_dir / "budget_variance_by_category_month.csv", index=False)

    monthly = comparison.groupby("budget_month", as_index=False).agg(
        budget_inr=("budget_amount", "sum"),
        actual_inr=("actual_expense", "sum"),
    )
    monthly["variance_inr"] = monthly["actual_inr"] - monthly["budget_inr"]
    monthly.to_csv(reports_dir / "monthly_budget_summary.csv", index=False)

    print(f"Budget total: INR {comparison['budget_amount'].sum():,.2f}")
    print(f"Actual total: INR {comparison['actual_expense'].sum():,.2f}")
    print(f"Over-budget category-months: {(comparison['variance_inr'] > 0).sum():,}")
    print("Reports written to reports/.")


if __name__ == "__main__":
    main()

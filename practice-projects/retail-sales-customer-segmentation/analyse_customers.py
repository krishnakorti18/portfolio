"""Create sales summaries and a descriptive RFM customer segmentation."""
from pathlib import Path
import pandas as pd


def main() -> None:
    project_dir = Path(__file__).resolve().parent
    data_path = project_dir / "data" / "retail_order_lines.csv"
    if not data_path.exists():
        raise FileNotFoundError("Run generate_data.py first to create the synthetic dataset.")

    df = pd.read_csv(data_path, parse_dates=["order_date"])
    df["net_sales"] = df["quantity"] * df["unit_price"] * (1 - df["discount_pct"])
    df["gross_profit"] = df["net_sales"] - df["quantity"] * df["unit_cost"]

    snapshot = df["order_date"].max() + pd.Timedelta(days=1)
    rfm = df.groupby("customer_id").agg(
        last_order_date=("order_date", "max"),
        frequency=("order_id", "nunique"),
        monetary=("net_sales", "sum"),
    )
    rfm["recency_days"] = (snapshot - rfm["last_order_date"]).dt.days

    # Rank scores are calculated relative to this generated sample.
    rfm["R_score"] = pd.qcut(
        rfm["recency_days"].rank(method="first"), 4, labels=[4, 3, 2, 1]
    ).astype(int)
    rfm["F_score"] = pd.qcut(
        rfm["frequency"].rank(method="first"), 4, labels=[1, 2, 3, 4]
    ).astype(int)
    rfm["M_score"] = pd.qcut(
        rfm["monetary"].rank(method="first"), 4, labels=[1, 2, 3, 4]
    ).astype(int)

    score = rfm["R_score"] + rfm["F_score"] + rfm["M_score"]
    rfm["segment"] = pd.cut(
        score,
        bins=[2, 5, 8, 10, 12],
        labels=["At Risk / Low Activity", "Needs Attention", "Potential Loyalist", "Champions"],
        include_lowest=True,
    ).astype(str)

    report_dir = project_dir / "reports"
    report_dir.mkdir(exist_ok=True)
    rfm.reset_index().to_csv(report_dir / "customer_rfm_segments.csv", index=False)
    df.groupby("category", as_index=False).agg(
        net_sales=("net_sales", "sum"),
        gross_profit=("gross_profit", "sum"),
        units_sold=("quantity", "sum"),
    ).to_csv(report_dir / "category_performance.csv", index=False)

    print(f"Transactions: {len(df):,}")
    print(f"Unique customers: {df['customer_id'].nunique():,}")
    print(f"Net sales: {df['net_sales'].sum():,.2f} (synthetic currency units)")
    print(f"Gross profit: {df['gross_profit'].sum():,.2f} (synthetic currency units)")
    print("Created reports/customer_rfm_segments.csv and category_performance.csv")


if __name__ == "__main__":
    main()

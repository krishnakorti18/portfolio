"""Summarise synthetic food-delivery operations using Pandas."""
from pathlib import Path
import pandas as pd


def main() -> None:
    project_dir = Path(__file__).resolve().parent
    source = project_dir / "data" / "food_delivery_orders.csv"
    if not source.exists():
        raise FileNotFoundError("Run generate_data.py before running this analysis.")

    df = pd.read_csv(source, parse_dates=["order_datetime"])
    delivered = df[df["order_status"] == "Delivered"].copy()
    delivered["on_time"] = delivered["actual_delivery_mins"] <= delivered["promised_delivery_mins"]
    df["order_hour"] = df["order_datetime"].dt.hour

    city_summary = df.groupby("city").agg(
        total_orders=("order_id", "count"),
        cancelled_orders=("order_status", lambda x: (x == "Cancelled").sum()),
    )
    city_summary["cancellation_rate_pct"] = (
        100 * city_summary["cancelled_orders"] / city_summary["total_orders"]
    ).round(2)

    partner_summary = delivered.groupby("delivery_partner").agg(
        delivered_orders=("order_id", "count"),
        avg_delivery_mins=("actual_delivery_mins", "mean"),
        on_time_rate_pct=("on_time", lambda x: 100 * x.mean()),
        avg_rating=("customer_rating", "mean"),
    ).round(2)

    hourly_summary = df.groupby("order_hour").agg(
        order_count=("order_id", "count"),
        cancellation_count=("order_status", lambda x: (x == "Cancelled").sum()),
    )

    reports = project_dir / "reports"
    reports.mkdir(exist_ok=True)
    city_summary.to_csv(reports / "city_performance.csv")
    partner_summary.to_csv(reports / "delivery_partner_performance.csv")
    hourly_summary.to_csv(reports / "hourly_orders.csv")

    print(f"Total orders: {len(df):,}")
    print(f"Cancellation rate: {(df['order_status'].eq('Cancelled').mean() * 100):.2f}%")
    print(f"Delivered orders: {len(delivered):,}")
    print(f"On-time delivery rate: {(delivered['on_time'].mean() * 100):.2f}%")
    print("Reports written to the reports/ directory.")


if __name__ == "__main__":
    main()

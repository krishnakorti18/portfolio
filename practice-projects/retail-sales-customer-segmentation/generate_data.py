"""Generate reproducible synthetic retail order lines.

Independent practice project by Krishna Korti. No real customer or sales data.
"""
from pathlib import Path
import numpy as np
import pandas as pd


def main() -> None:
    rng = np.random.default_rng(20261223)
    n = 2200
    customer_ids = rng.choice([f"C{i:04d}" for i in range(1, 451)], size=n)
    categories = np.array(["Electronics", "Home", "Office", "Fashion", "Sports"])
    category = rng.choice(categories, size=n, p=[.22, .20, .18, .25, .15])
    price_ranges = {
        "Electronics": (500, 24000),
        "Home": (150, 6000),
        "Office": (40, 2500),
        "Fashion": (200, 5000),
        "Sports": (250, 8500),
    }
    unit_price = np.array([rng.uniform(*price_ranges[c]) for c in category]).round(2)
    unit_cost = (unit_price * rng.uniform(.42, .78, size=n)).round(2)
    quantity = rng.integers(1, 6, size=n)
    discount = rng.choice([0, .05, .10, .15, .20], size=n, p=[.38, .20, .22, .14, .06])
    dates = pd.to_datetime(rng.choice(pd.date_range("2025-01-01", "2025-12-31"), size=n))
    regions = rng.choice(["North", "South", "East", "West", "Central"], size=n)
    products = [f"{c[:3].upper()}-{int(k):03d}" for c, k in zip(category, rng.integers(1, 81, size=n))]

    frame = pd.DataFrame({
        "order_line_id": [f"OL{i:06d}" for i in range(1, n + 1)],
        "order_id": [f"ORD{int(x):06d}" for x in rng.integers(1, 1701, size=n)],
        "customer_id": customer_ids,
        "product_id": products,
        "category": category,
        "region": regions,
        "order_date": dates.strftime("%Y-%m-%d"),
        "quantity": quantity,
        "unit_price": unit_price,
        "unit_cost": unit_cost,
        "discount_pct": discount,
    })
    out_dir = Path(__file__).resolve().parent / "data"
    out_dir.mkdir(parents=True, exist_ok=True)
    path = out_dir / "retail_order_lines.csv"
    frame.to_csv(path, index=False)
    print(f"Created {len(frame):,} synthetic order lines at {path}")


if __name__ == "__main__":
    main()

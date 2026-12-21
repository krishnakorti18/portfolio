"""Generate a reproducible synthetic inventory snapshot for SQL practice.

Independent portfolio practice project by Krishna Korti.
All product, warehouse, demand, and cost values are simulated.
"""
from pathlib import Path

import numpy as np
import pandas as pd


def main() -> None:
    rng = np.random.default_rng(31)
    row_count = 180

    categories = ["Electronics", "Home", "Office", "Accessories", "Appliances"]
    warehouses = ["Bengaluru", "Mumbai", "Delhi", "Hyderabad"]
    category_cost = {
        "Electronics": (800, 18000),
        "Home": (150, 4500),
        "Office": (40, 1800),
        "Accessories": (80, 2500),
        "Appliances": (1200, 22000),
    }

    rows = []
    for index in range(1, row_count + 1):
        category = str(rng.choice(categories))
        warehouse = str(rng.choice(warehouses))
        demand = float(rng.uniform(1, 35))
        lead_days = int(rng.integers(2, 26))
        safety_stock = int(np.ceil(demand * lead_days * rng.uniform(0.15, 0.40)))
        reorder_point = demand * lead_days + safety_stock
        on_hand = int(max(0, reorder_point * rng.uniform(0.20, 1.85)))
        cost_low, cost_high = category_cost[category]
        unit_cost = round(float(rng.uniform(cost_low, cost_high)), 2)

        rows.append(
            {
                "snapshot_date": "2025-12-01",
                "product_id": f"SKU{index:04d}",
                "product_name": f"{category} Item {index:03d}",
                "category": category,
                "warehouse": warehouse,
                "on_hand_qty": on_hand,
                "avg_daily_demand": round(demand, 2),
                "supplier_lead_days": lead_days,
                "safety_stock_units": safety_stock,
                "unit_cost": unit_cost,
            }
        )

    frame = pd.DataFrame(rows)
    output_dir = Path(__file__).resolve().parent / "data"
    output_dir.mkdir(parents=True, exist_ok=True)
    output_path = output_dir / "inventory_snapshot.csv"
    frame.to_csv(output_path, index=False)
    print(f"Created {len(frame):,} synthetic inventory rows: {output_path}")


if __name__ == "__main__":
    main()

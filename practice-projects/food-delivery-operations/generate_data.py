"""Generate synthetic food-delivery orders for SQL/Python practice.

Independent practice project by Krishna Korti. All entities and values are fake.
"""
from pathlib import Path
import numpy as np
import pandas as pd


def main() -> None:
    rng = np.random.default_rng(20261224)
    n = 1800
    cities = np.array(["Bengaluru", "Mumbai", "Delhi", "Hyderabad", "Pune"])
    partners = np.array(["Partner A", "Partner B", "Partner C", "Partner D"])
    restaurant_ids = [f"REST{i:03d}" for i in range(1, 61)]

    city = rng.choice(cities, size=n)
    partner = rng.choice(partners, size=n)
    restaurant = rng.choice(restaurant_ids, size=n)
    base_date = pd.Timestamp("2025-07-01")
    dates = base_date + pd.to_timedelta(rng.integers(0, 180, size=n), unit="D")
    hours = rng.choice(np.arange(8, 24), size=n, p=np.array([1,1,1,1,1,1,1,1,1,1.2,1.5,1.8,2,1.8,1.5,1.2]) / 20.8)
    minutes = rng.integers(0, 60, size=n)
    order_times = dates + pd.to_timedelta(hours, unit="h") + pd.to_timedelta(minutes, unit="m")

    status = rng.choice(["Delivered", "Cancelled"], size=n, p=[.94, .06])
    promised = rng.integers(25, 56, size=n)
    partner_effect = pd.Series(partner).map({
        "Partner A": -3, "Partner B": 1, "Partner C": 3, "Partner D": 0
    }).to_numpy()
    traffic_effect = np.where((hours >= 18) & (hours <= 22), 7, 0)
    prep_effect = rng.normal(0, 7, size=n)
    actual = np.maximum(10, promised + partner_effect + traffic_effect + prep_effect).round().astype(int)
    actual = np.where(status == "Delivered", actual, np.nan)
    rating = np.where(
        status == "Delivered",
        np.clip(np.rint(5 - (np.nan_to_num(actual, nan=0) - promised) / 16 + rng.normal(0, .65, n)), 1, 5),
        np.nan,
    )

    frame = pd.DataFrame({
        "order_id": [f"FD{i:06d}" for i in range(1, n + 1)],
        "order_datetime": order_times.strftime("%Y-%m-%d %H:%M:%S"),
        "city": city,
        "restaurant_id": restaurant,
        "delivery_partner": partner,
        "order_amount": rng.uniform(120, 1800, size=n).round(2),
        "delivery_fee": rng.uniform(15, 95, size=n).round(2),
        "promised_delivery_mins": promised,
        "actual_delivery_mins": actual,
        "order_status": status,
        "customer_rating": rating,
    })

    out = Path(__file__).resolve().parent / "data"
    out.mkdir(parents=True, exist_ok=True)
    path = out / "food_delivery_orders.csv"
    frame.to_csv(path, index=False)
    print(f"Created {len(frame):,} synthetic food-delivery orders: {path}")


if __name__ == "__main__":
    main()

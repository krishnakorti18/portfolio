"""Create synthetic marketing campaign data for SQL practice.

Independent portfolio practice project by Krishna Korti.
No real campaign, customer, or advertising data is used.
"""
from pathlib import Path

import numpy as np
import pandas as pd


def main() -> None:
    rng = np.random.default_rng(23)
    row_count = 240

    channels = ["Search", "Social", "Email", "Display", "Video"]
    regions = ["North", "South", "East", "West", "Central"]
    channel_ctr = {
        "Search": 0.045,
        "Social": 0.022,
        "Email": 0.060,
        "Display": 0.010,
        "Video": 0.018,
    }
    channel_conversion = {
        "Search": 0.075,
        "Social": 0.035,
        "Email": 0.090,
        "Display": 0.018,
        "Video": 0.028,
    }

    selected_channels = rng.choice(channels, size=row_count)
    selected_regions = rng.choice(regions, size=row_count)
    spend = rng.uniform(500, 18000, size=row_count).round(2)
    impressions = np.maximum(
        1000, (spend * rng.uniform(25, 70, size=row_count)).astype(int)
    )
    clicks = np.array(
        [
            rng.binomial(int(impressions[i]), channel_ctr[selected_channels[i]])
            for i in range(row_count)
        ]
    )
    conversions = np.array(
        [
            rng.binomial(int(clicks[i]), channel_conversion[selected_channels[i]])
            for i in range(row_count)
        ]
    )
    average_order_value = rng.uniform(35, 180, size=row_count)
    revenue = (conversions * average_order_value * rng.uniform(0.85, 1.20, row_count)).round(2)

    start_dates = pd.to_datetime(
        rng.choice(pd.date_range("2025-01-01", "2025-12-01", freq="D"), size=row_count)
    )
    end_dates = start_dates + pd.to_timedelta(rng.integers(7, 46, size=row_count), unit="D")

    frame = pd.DataFrame(
        {
            "campaign_id": [f"CMP{i:04d}" for i in range(1, row_count + 1)],
            "campaign_name": [f"{selected_channels[i]} Campaign {i + 1:03d}" for i in range(row_count)],
            "channel": selected_channels,
            "region": selected_regions,
            "start_date": start_dates.strftime("%Y-%m-%d"),
            "end_date": end_dates.strftime("%Y-%m-%d"),
            "impressions": impressions,
            "clicks": clicks,
            "conversions": conversions,
            "spend": spend,
            "revenue": revenue,
        }
    )

    output_dir = Path(__file__).resolve().parent / "data"
    output_dir.mkdir(parents=True, exist_ok=True)
    output_path = output_dir / "marketing_campaigns.csv"
    frame.to_csv(output_path, index=False)
    print(f"Created {len(frame):,} synthetic campaigns: {output_path}")


if __name__ == "__main__":
    main()

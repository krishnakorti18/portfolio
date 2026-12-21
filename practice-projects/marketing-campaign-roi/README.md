# Marketing Campaign ROI Analysis | SQL + Python

**Prepared by:** Krishna Korti  
**Project type:** Independent portfolio practice project  
**Data:** Fully synthetic; generated locally by the included script

## Business objective
Compare campaign performance across marketing channels and regions using reach, engagement, conversion, acquisition cost, and return on ad spend.

## Tools
Python, Pandas, NumPy, Microsoft SQL Server, T-SQL.

## Included files
- `generate_data.py` — generates a reproducible synthetic campaign dataset.
- `campaign_analysis.sql` — creates the target table and contains campaign, channel, and region analysis queries.
- `requirements.txt` — Python dependencies.
- `data/` — created locally by the generator; not committed.

## Key metrics
- Click-through rate (CTR) = clicks / impressions.
- Click-to-conversion rate = conversions / clicks.
- Cost per acquisition (CPA) = spend / conversions.
- Return on ad spend (ROAS) = attributed revenue / spend.

The SQL uses ratio-of-sums for grouped rates rather than averaging campaign-level percentages.

## Run locally
1. Install Python requirements: `python -m pip install -r requirements.txt`.
2. Run `python generate_data.py` to create `data/marketing_campaigns.csv`.
3. Open `campaign_analysis.sql` in SQL Server Management Studio and execute the table-creation section.
4. Use SSMS Import Flat File / Import Data to load the generated CSV into `dbo.CampaignPerformance`.
5. Execute the analysis queries.

## Analysis questions
Which channels have the strongest ROAS? Which regions have the highest conversion efficiency? Which campaigns spend heavily without generating comparable revenue? How does campaign performance vary by month?

## Limitations
All spend, impressions, clicks, conversions, and revenue are simulated. They do not describe real campaigns, clients, or company results. ROAS is only meaningful when revenue attribution assumptions are defined; this dataset uses a simplified simulated attribution rule.

**Portfolio attribution:** Independent practice project prepared for Krishna Korti. Not client work and not part of Nielsen Sports employment.

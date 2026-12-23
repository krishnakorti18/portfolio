# Retail Sales & Customer Segmentation | SQL + Python

**Prepared by:** Krishna Korti  
**Project type:** Independent portfolio practice project  
**Dataset:** Generated synthetic retail transactions

## Business objective
Analyse sales and profit by product category, region, and month, then create a simple customer RFM segmentation using recency, frequency, and monetary value.

## Tools
Python, Pandas, NumPy, Microsoft SQL Server, T-SQL.

## Files
- `generate_data.py` — creates repeatable synthetic order-line transactions.
- `analyse_customers.py` — calculates sales summaries and RFM scores with Pandas.
- `retail_sales_analysis.sql` — SQL Server table definition and analysis queries.
- `requirements.txt` — Python dependencies.
- `data/` and `reports/` — generated locally; excluded from Git.

## Run locally
1. Install dependencies: `python -m pip install -r requirements.txt`.
2. Run `python generate_data.py`.
3. Run `python analyse_customers.py` to create customer segment and category summaries.
4. In SSMS, execute the table-creation section of `retail_sales_analysis.sql`.
5. Import `data/retail_order_lines.csv` into `dbo.RetailOrderLines`.
6. Run the SQL analysis queries.

## Analysis questions
- Which categories, regions, and months contribute the most sales and gross profit?
- How concentrated is revenue among repeat customers?
- Which customers are recent, frequent, and high-spending under the synthetic RFM scheme?
- Which products or categories have low margins?

## Metric definitions
Net sales = quantity × unit price × (1 − discount rate).  
Gross profit = net sales − quantity × unit cost.  
RFM is a descriptive segmentation based on the generated snapshot date and does not predict future behaviour.

## Limitations
All orders, customers, products, and amounts are simulated. This is an educational analysis, not actual commercial performance. Validate tax, returns, shipping, and accounting treatment before using similar logic with authorised business data.

**Attribution:** Independent practice project prepared for Krishna Korti. Not client work and not part of Nielsen Sports employment.

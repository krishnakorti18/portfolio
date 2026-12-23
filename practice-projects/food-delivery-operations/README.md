# Food Delivery Operations Analysis | SQL + Python

**Prepared by:** Krishna Korti  
**Project type:** Independent portfolio practice project  
**Dataset:** Generated synthetic food-delivery orders

## Business objective
Understand order volume, cancellations, delivery speed, service-level performance, customer ratings, and operational differences by city, restaurant, delivery partner, and hour of day.

## Tools
Python, Pandas, NumPy, Microsoft SQL Server, T-SQL.

## Files
- `generate_data.py` — creates deterministic synthetic order records.
- `analyse_operations.py` — calculates operational summaries using Pandas.
- `food_delivery_analysis.sql` — SQL Server table and operational queries.
- `requirements.txt` — Python dependencies.
- `data/` and `reports/` — generated locally and excluded from Git.

## Run locally
1. Install: `python -m pip install -r requirements.txt`.
2. Generate: `python generate_data.py`.
3. Summarise: `python analyse_operations.py`.
4. Execute the table definition in SSMS.
5. Import `data/food_delivery_orders.csv` into `dbo.FoodDeliveryOrders`.
6. Run the SQL queries.

## KPI definitions
- Cancellation rate = cancelled orders / all placed orders.
- On-time delivery rate = delivered orders delivered within promised minutes / delivered orders.
- Average delivery time = average actual delivery minutes for delivered orders only.
- Average rating = average rating on delivered orders with a recorded rating.

## Analysis questions
Which cities have the highest cancellation rate? Which partners have the strongest on-time delivery? How does delivery time vary by hour? Which restaurants receive lower ratings in the synthetic sample?

## Limitations
All restaurants, partners, orders, fees, delivery times, and ratings are simulated. This is a learning example, not an assessment of any real food-delivery company. Definitions such as cancelled-order treatment, preparation time, and service-level promise should be agreed with stakeholders before using real data.

**Attribution:** Independent practice project prepared for Krishna Korti. Not client work and not part of Nielsen Sports employment.

# Sales Performance Dashboard

**Domain:** Sales Analytics · **Tools:** Power BI, Excel, DAX, Power Query

## Objective
Monitor sales, orders, profit, average order value, product/category performance, regional sales, and sales trends.

## Dashboard scope
The project brief specifies Total Sales, Total Orders, Total Profit, and Average Order Value; monthly and quarterly trends; Top 10 Products; category-wise sales; sales by region; profit versus sales; and slicers for year, product category, region, and sales channel.

## KPI definitions to verify
- Total Sales: sum of sales amount.
- Total Orders: distinct count of Order ID.
- Total Profit: sum of profit.
- Average Order Value: Total Sales divided by distinct Order ID count.

## Development note
A distinct-order count mismatch was encountered during development. Check table grain, duplicate order IDs, relationships, filter context, and visual interactions before considering the KPI final.

## Files to attach
Final PBIX, approved workbook/source data, DAX measures, model diagram, and screenshots are not yet committed here.

## Validation
Reconcile card totals against source queries or a pivot. Document currency assumptions and any conversion applied.

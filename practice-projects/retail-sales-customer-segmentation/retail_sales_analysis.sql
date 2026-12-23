/*
Retail Sales & Customer Segmentation
Prepared by Krishna Korti - independent synthetic-data practice project.
Create the table, import data/retail_order_lines.csv through SSMS, then run queries.
*/
IF OBJECT_ID('dbo.RetailOrderLines', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.RetailOrderLines
    (
        order_line_id VARCHAR(20) NOT NULL PRIMARY KEY,
        order_id      VARCHAR(20) NOT NULL,
        customer_id   VARCHAR(20) NOT NULL,
        product_id    VARCHAR(20) NOT NULL,
        category      VARCHAR(30) NOT NULL,
        region        VARCHAR(20) NOT NULL,
        order_date    DATE NOT NULL,
        quantity      INT NOT NULL,
        unit_price    DECIMAL(14,2) NOT NULL,
        unit_cost     DECIMAL(14,2) NOT NULL,
        discount_pct  DECIMAL(5,4) NOT NULL,
        CONSTRAINT CK_Retail_Quantity CHECK (quantity > 0),
        CONSTRAINT CK_Retail_Prices CHECK (unit_price >= 0 AND unit_cost >= 0),
        CONSTRAINT CK_Retail_Discount CHECK (discount_pct BETWEEN 0 AND 1)
    );
    CREATE INDEX IX_Retail_OrderDate ON dbo.RetailOrderLines(order_date);
    CREATE INDEX IX_Retail_Customer ON dbo.RetailOrderLines(customer_id);
END;
GO

/* Overall KPIs */
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS unique_customers,
    SUM(quantity) AS units_sold,
    SUM(quantity * unit_price * (1 - discount_pct)) AS net_sales,
    SUM(quantity * unit_price * (1 - discount_pct) - quantity * unit_cost) AS gross_profit
FROM dbo.RetailOrderLines;

/* Category and region performance */
SELECT
    category,
    region,
    SUM(quantity * unit_price * (1 - discount_pct)) AS net_sales,
    SUM(quantity * unit_price * (1 - discount_pct) - quantity * unit_cost) AS gross_profit
FROM dbo.RetailOrderLines
GROUP BY category, region
ORDER BY net_sales DESC;

/* Monthly sales trend */
SELECT
    YEAR(order_date) AS sales_year,
    MONTH(order_date) AS sales_month,
    SUM(quantity * unit_price * (1 - discount_pct)) AS net_sales,
    SUM(quantity * unit_price * (1 - discount_pct) - quantity * unit_cost) AS gross_profit
FROM dbo.RetailOrderLines
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY sales_year, sales_month;

/* Customer frequency and monetary value */
SELECT
    customer_id,
    COUNT(DISTINCT order_id) AS order_frequency,
    SUM(quantity * unit_price * (1 - discount_pct)) AS monetary_value,
    MAX(order_date) AS last_order_date
FROM dbo.RetailOrderLines
GROUP BY customer_id
ORDER BY monetary_value DESC;

/* Data validation */
SELECT
    COUNT(*) AS row_count,
    COUNT(DISTINCT order_line_id) AS unique_order_lines,
    SUM(CASE WHEN quantity <= 0 THEN 1 ELSE 0 END) AS invalid_quantity_rows,
    SUM(CASE WHEN discount_pct NOT BETWEEN 0 AND 1 THEN 1 ELSE 0 END) AS invalid_discount_rows
FROM dbo.RetailOrderLines;

/*
Food Delivery Operations Analysis
Prepared by Krishna Korti - synthetic independent practice project.
Create table, import data/food_delivery_orders.csv using SSMS, then run.
*/
IF OBJECT_ID('dbo.FoodDeliveryOrders', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.FoodDeliveryOrders
    (
        order_id                 VARCHAR(20) NOT NULL PRIMARY KEY,
        order_datetime           DATETIME2 NOT NULL,
        city                     VARCHAR(30) NOT NULL,
        restaurant_id            VARCHAR(20) NOT NULL,
        delivery_partner         VARCHAR(30) NOT NULL,
        order_amount             DECIMAL(12,2) NOT NULL,
        delivery_fee             DECIMAL(10,2) NOT NULL,
        promised_delivery_mins   INT NOT NULL,
        actual_delivery_mins     INT NULL,
        order_status             VARCHAR(15) NOT NULL,
        customer_rating           TINYINT NULL,
        CONSTRAINT CK_FD_Amount CHECK (order_amount >= 0 AND delivery_fee >= 0),
        CONSTRAINT CK_FD_Promised CHECK (promised_delivery_mins > 0),
        CONSTRAINT CK_FD_Actual CHECK (actual_delivery_mins IS NULL OR actual_delivery_mins > 0),
        CONSTRAINT CK_FD_Status CHECK (order_status IN ('Delivered','Cancelled')),
        CONSTRAINT CK_FD_Rating CHECK (customer_rating IS NULL OR customer_rating BETWEEN 1 AND 5)
    );
    CREATE INDEX IX_FD_DateCity ON dbo.FoodDeliveryOrders(order_datetime, city);
    CREATE INDEX IX_FD_Partner ON dbo.FoodDeliveryOrders(delivery_partner);
END;
GO

/* Overall order and cancellation KPIs */
SELECT
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END) AS delivered_orders,
    SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_orders,
    CAST(100.0 * SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0) AS DECIMAL(8,2)) AS cancellation_rate_pct
FROM dbo.FoodDeliveryOrders;

/* Delivery time and on-time performance; cancelled orders excluded */
SELECT
    delivery_partner,
    COUNT(*) AS delivered_orders,
    AVG(CAST(actual_delivery_mins AS DECIMAL(10,2))) AS avg_delivery_mins,
    CAST(100.0 * AVG(CASE WHEN actual_delivery_mins <= promised_delivery_mins
                          THEN 1.0 ELSE 0.0 END) AS DECIMAL(8,2)) AS on_time_rate_pct,
    AVG(CAST(customer_rating AS DECIMAL(5,2))) AS avg_rating
FROM dbo.FoodDeliveryOrders
WHERE order_status = 'Delivered'
GROUP BY delivery_partner
ORDER BY on_time_rate_pct DESC;

/* City cancellation comparison */
SELECT
    city,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancellations,
    CAST(100.0 * SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0) AS DECIMAL(8,2)) AS cancellation_rate_pct
FROM dbo.FoodDeliveryOrders
GROUP BY city
ORDER BY cancellation_rate_pct DESC;

/* Hourly order volume */
SELECT
    DATEPART(HOUR, order_datetime) AS order_hour,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancellations
FROM dbo.FoodDeliveryOrders
GROUP BY DATEPART(HOUR, order_datetime)
ORDER BY order_hour;

/* Restaurant performance */
SELECT
    restaurant_id,
    COUNT(*) AS total_orders,
    AVG(CASE WHEN order_status = 'Delivered'
        THEN CAST(customer_rating AS DECIMAL(5,2)) END) AS avg_rating,
    AVG(CASE WHEN order_status = 'Delivered'
        THEN CAST(actual_delivery_mins AS DECIMAL(10,2)) END) AS avg_delivery_mins
FROM dbo.FoodDeliveryOrders
GROUP BY restaurant_id
HAVING COUNT(*) >= 10
ORDER BY avg_rating ASC;

/* Data quality */
SELECT
    COUNT(*) AS row_count,
    COUNT(DISTINCT order_id) AS unique_order_ids,
    SUM(CASE WHEN order_status = 'Delivered' AND actual_delivery_mins IS NULL THEN 1 ELSE 0 END) AS delivered_missing_time,
    SUM(CASE WHEN order_status = 'Cancelled' AND actual_delivery_mins IS NOT NULL THEN 1 ELSE 0 END) AS cancelled_with_delivery_time
FROM dbo.FoodDeliveryOrders;

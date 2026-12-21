/*
Inventory Reorder & Stockout Analysis
Prepared by Krishna Korti
Independent practice project using synthetic data only.

Run in SQL Server Management Studio. After creating the table,
import data/inventory_snapshot.csv into dbo.InventorySnapshot.
*/

IF OBJECT_ID('dbo.InventorySnapshot', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.InventorySnapshot
    (
        snapshot_date       DATE            NOT NULL,
        product_id          VARCHAR(15)     NOT NULL,
        product_name        VARCHAR(120)    NOT NULL,
        category            VARCHAR(40)     NOT NULL,
        warehouse           VARCHAR(40)     NOT NULL,
        on_hand_qty         INT             NOT NULL,
        avg_daily_demand    DECIMAL(12,2)   NOT NULL,
        supplier_lead_days  INT             NOT NULL,
        safety_stock_units  INT             NOT NULL,
        unit_cost           DECIMAL(14,2)   NOT NULL,
        CONSTRAINT PK_InventorySnapshot PRIMARY KEY (snapshot_date, product_id, warehouse),
        CONSTRAINT CK_Inventory_OnHand CHECK (on_hand_qty >= 0),
        CONSTRAINT CK_Inventory_Demand CHECK (avg_daily_demand > 0),
        CONSTRAINT CK_Inventory_Lead CHECK (supplier_lead_days >= 0),
        CONSTRAINT CK_Inventory_Safety CHECK (safety_stock_units >= 0),
        CONSTRAINT CK_Inventory_Cost CHECK (unit_cost >= 0)
    );

    CREATE INDEX IX_Inventory_Warehouse_Category
        ON dbo.InventorySnapshot(warehouse, category);
END;
GO

/* Base metrics for each product and warehouse */
WITH InventoryMetrics AS
(
    SELECT
        snapshot_date,
        product_id,
        product_name,
        category,
        warehouse,
        on_hand_qty,
        avg_daily_demand,
        supplier_lead_days,
        safety_stock_units,
        unit_cost,
        CAST(avg_daily_demand * supplier_lead_days + safety_stock_units AS DECIMAL(14,2)) AS reorder_point,
        CAST(on_hand_qty * 1.0 / NULLIF(avg_daily_demand, 0) AS DECIMAL(14,2)) AS days_of_cover,
        CAST(on_hand_qty * unit_cost AS DECIMAL(16,2)) AS inventory_value,
        CASE
            WHEN on_hand_qty <= avg_daily_demand * supplier_lead_days + safety_stock_units
                THEN 'REORDER'
            ELSE 'HEALTHY'
        END AS stock_status
    FROM dbo.InventorySnapshot
)
SELECT *
FROM InventoryMetrics
ORDER BY
    CASE WHEN stock_status = 'REORDER' THEN 0 ELSE 1 END,
    days_of_cover ASC;

/* Reorder exposure by warehouse */
WITH InventoryMetrics AS
(
    SELECT
        warehouse,
        category,
        on_hand_qty,
        unit_cost,
        CASE
            WHEN on_hand_qty <= avg_daily_demand * supplier_lead_days + safety_stock_units
                THEN 1 ELSE 0
        END AS reorder_flag
    FROM dbo.InventorySnapshot
)
SELECT
    warehouse,
    COUNT(*) AS product_count,
    SUM(reorder_flag) AS products_to_reorder,
    CAST(100.0 * SUM(reorder_flag) / NULLIF(COUNT(*), 0) AS DECIMAL(8,2)) AS reorder_rate_pct,
    CAST(SUM(on_hand_qty * unit_cost) AS DECIMAL(18,2)) AS inventory_value
FROM InventoryMetrics
GROUP BY warehouse
ORDER BY products_to_reorder DESC;

/* Category-level stock position */
SELECT
    category,
    COUNT(*) AS product_count,
    SUM(on_hand_qty) AS units_on_hand,
    CAST(SUM(on_hand_qty * unit_cost) AS DECIMAL(18,2)) AS inventory_value,
    SUM(
        CASE
            WHEN on_hand_qty <= avg_daily_demand * supplier_lead_days + safety_stock_units
            THEN 1 ELSE 0
        END
    ) AS reorder_count
FROM dbo.InventorySnapshot
GROUP BY category
ORDER BY reorder_count DESC;

/* Data quality checks */
SELECT
    SUM(CASE WHEN on_hand_qty < 0 THEN 1 ELSE 0 END) AS negative_stock_rows,
    SUM(CASE WHEN avg_daily_demand <= 0 THEN 1 ELSE 0 END) AS nonpositive_demand_rows,
    SUM(CASE WHEN supplier_lead_days < 0 THEN 1 ELSE 0 END) AS negative_lead_time_rows,
    SUM(CASE WHEN unit_cost < 0 THEN 1 ELSE 0 END) AS negative_cost_rows
FROM dbo.InventorySnapshot;

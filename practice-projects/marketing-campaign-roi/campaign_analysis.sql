/*
Marketing Campaign ROI Analysis
Prepared by Krishna Korti
Independent practice project using synthetic data only.

Run this script in SQL Server Management Studio.
After creating the table, import data/marketing_campaigns.csv into
dbo.CampaignPerformance using SSMS Import Flat File / Import Data.
*/

IF OBJECT_ID('dbo.CampaignPerformance', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.CampaignPerformance
    (
        campaign_id    VARCHAR(12)    NOT NULL PRIMARY KEY,
        campaign_name  VARCHAR(120)   NOT NULL,
        channel        VARCHAR(30)    NOT NULL,
        region         VARCHAR(30)    NOT NULL,
        start_date     DATE           NOT NULL,
        end_date       DATE           NOT NULL,
        impressions    INT            NOT NULL,
        clicks         INT            NOT NULL,
        conversions    INT            NOT NULL,
        spend          DECIMAL(14,2)  NOT NULL,
        revenue        DECIMAL(14,2)  NOT NULL,
        CONSTRAINT CK_Campaign_Impressions CHECK (impressions >= 0),
        CONSTRAINT CK_Campaign_Clicks CHECK (clicks >= 0 AND clicks <= impressions),
        CONSTRAINT CK_Campaign_Conversions CHECK (conversions >= 0 AND conversions <= clicks),
        CONSTRAINT CK_Campaign_Spend CHECK (spend >= 0),
        CONSTRAINT CK_Campaign_Revenue CHECK (revenue >= 0),
        CONSTRAINT CK_Campaign_Dates CHECK (end_date >= start_date)
    );
END;
GO

/* 1. Campaign-level performance */
SELECT
    campaign_id,
    campaign_name,
    channel,
    region,
    impressions,
    clicks,
    conversions,
    spend,
    revenue,
    CAST(100.0 * clicks / NULLIF(impressions, 0) AS DECIMAL(8,2)) AS ctr_pct,
    CAST(100.0 * conversions / NULLIF(clicks, 0) AS DECIMAL(8,2)) AS click_to_conversion_pct,
    CAST(spend / NULLIF(conversions, 0) AS DECIMAL(12,2)) AS cost_per_acquisition,
    CAST(revenue / NULLIF(spend, 0) AS DECIMAL(12,2)) AS roas
FROM dbo.CampaignPerformance
ORDER BY roas DESC;

/* 2. Channel comparison using weighted (ratio-of-sums) rates */
SELECT
    channel,
    COUNT(*) AS campaign_count,
    SUM(impressions) AS impressions,
    SUM(clicks) AS clicks,
    SUM(conversions) AS conversions,
    SUM(spend) AS total_spend,
    SUM(revenue) AS attributed_revenue,
    CAST(100.0 * SUM(clicks) / NULLIF(SUM(impressions), 0) AS DECIMAL(8,2)) AS ctr_pct,
    CAST(100.0 * SUM(conversions) / NULLIF(SUM(clicks), 0) AS DECIMAL(8,2)) AS conversion_rate_pct,
    CAST(SUM(spend) / NULLIF(SUM(conversions), 0) AS DECIMAL(12,2)) AS cpa,
    CAST(SUM(revenue) / NULLIF(SUM(spend), 0) AS DECIMAL(12,2)) AS roas
FROM dbo.CampaignPerformance
GROUP BY channel
ORDER BY roas DESC;

/* 3. Regional performance */
SELECT
    region,
    COUNT(*) AS campaign_count,
    SUM(spend) AS total_spend,
    SUM(conversions) AS conversions,
    SUM(revenue) AS revenue,
    CAST(SUM(revenue) / NULLIF(SUM(spend), 0) AS DECIMAL(12,2)) AS roas
FROM dbo.CampaignPerformance
GROUP BY region
ORDER BY roas DESC;

/* 4. Monthly performance by campaign start month */
SELECT
    YEAR(start_date) AS campaign_year,
    MONTH(start_date) AS campaign_month,
    channel,
    SUM(spend) AS spend,
    SUM(revenue) AS revenue,
    SUM(conversions) AS conversions,
    CAST(SUM(revenue) / NULLIF(SUM(spend), 0) AS DECIMAL(12,2)) AS roas
FROM dbo.CampaignPerformance
GROUP BY YEAR(start_date), MONTH(start_date), channel
ORDER BY campaign_year, campaign_month, channel;

/* 5. Data quality checks */
SELECT
    SUM(CASE WHEN clicks > impressions THEN 1 ELSE 0 END) AS clicks_exceed_impressions,
    SUM(CASE WHEN conversions > clicks THEN 1 ELSE 0 END) AS conversions_exceed_clicks,
    SUM(CASE WHEN spend < 0 OR revenue < 0 THEN 1 ELSE 0 END) AS invalid_financial_rows,
    SUM(CASE WHEN end_date < start_date THEN 1 ELSE 0 END) AS invalid_date_ranges
FROM dbo.CampaignPerformance;

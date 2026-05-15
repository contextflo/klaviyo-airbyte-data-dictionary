-- Klaviyo: Reporting Queries
-- Prefix table names with your DATABASE.SCHEMA (e.g., ANALYTICS.KLAVIYO.CAMPAIGN_VALUES_REPORTS)
-- Note: These tables may be empty if reporting streams are not configured in Airbyte.

-- Campaign open and click rates
SELECT
    CAMPAIGN_ID,
    SEND_CHANNEL,
    STATISTICS:opens::INT           AS opens,
    STATISTICS:open_rate::FLOAT     AS open_rate,
    STATISTICS:clicks::INT          AS clicks,
    STATISTICS:click_rate::FLOAT    AS click_rate,
    STATISTICS:delivered::INT       AS delivered
FROM CAMPAIGN_VALUES_REPORTS
ORDER BY STATISTICS:delivered DESC;

-- Flow performance over time
-- STATISTICS fields are arrays of daily values; use LATERAL FLATTEN to expand them
WITH flow_daily AS (
    SELECT
        r.DATE,
        r.FLOW_ID,
        d.INDEX AS day_index,
        r.STATISTICS:delivered[d.INDEX]::INT AS delivered,
        r.STATISTICS:opens[d.INDEX]::INT AS opens,
        r.STATISTICS:clicks[d.INDEX]::INT AS clicks,
        r.STATISTICS:conversions[d.INDEX]::INT AS conversions,
        r.STATISTICS:conversion_value[d.INDEX]::FLOAT AS revenue
    FROM FLOW_SERIES_REPORTS r,
        LATERAL FLATTEN(input => r.STATISTICS:delivered) d
)
SELECT
    FLOW_ID,
    SUM(delivered) AS total_delivered,
    SUM(opens) AS total_opens,
    SUM(clicks) AS total_clicks,
    SUM(conversions) AS total_conversions,
    SUM(revenue) AS total_revenue
FROM flow_daily
GROUP BY FLOW_ID
ORDER BY total_delivered DESC;

-- Find conversion metric IDs to configure Airbyte reporting streams
SELECT ID, ATTRIBUTES:name::STRING AS metric_name
FROM METRICS
WHERE ATTRIBUTES:name::STRING IN ('Placed Order', 'Started Checkout', 'Added to Cart');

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
SELECT
    DATE,
    FLOW_ID,
    STATISTICS:opens::INT           AS opens,
    STATISTICS:clicks::INT          AS clicks,
    STATISTICS:conversions::INT     AS conversions,
    STATISTICS:conversion_value::FLOAT AS revenue
FROM FLOW_SERIES_REPORTS
ORDER BY DATE DESC;

-- Find conversion metric IDs to configure Airbyte reporting streams
SELECT ID, ATTRIBUTES:name::STRING AS metric_name
FROM METRICS
WHERE ATTRIBUTES:name::STRING IN ('Placed Order', 'Started Checkout', 'Added to Cart');

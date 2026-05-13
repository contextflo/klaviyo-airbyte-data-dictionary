-- Klaviyo: Metric Queries
-- Prefix table names with your DATABASE.SCHEMA (e.g., ANALYTICS.KLAVIYO.METRICS)

-- List all metrics
SELECT
    ID,
    ATTRIBUTES:name::STRING          AS metric_name,
    ATTRIBUTES:integration:name::STRING AS integration_name,
    ATTRIBUTES:created::TIMESTAMP    AS created_at
FROM METRICS
ORDER BY ATTRIBUTES:name;

-- Find metric ID for a specific event type (useful for reporting config)
SELECT ID, ATTRIBUTES:name::STRING AS metric_name
FROM METRICS
WHERE ATTRIBUTES:name::STRING = 'Placed Order';

-- Event counts per metric (join to EVENTS_DETAILED)
SELECT
    m.ATTRIBUTES:name::STRING AS metric_name,
    COUNT(*) AS event_count
FROM EVENTS_DETAILED e
JOIN METRICS m
  ON e.RELATIONSHIPS:metric:data:id::STRING = m.ID
GROUP BY 1
ORDER BY 2 DESC;

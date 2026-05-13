-- Klaviyo: Flow Queries
-- Prefix table names with your DATABASE.SCHEMA (e.g., ANALYTICS.KLAVIYO.FLOWS)

-- All active flows
SELECT
    ID,
    ATTRIBUTES:name::STRING         AS flow_name,
    ATTRIBUTES:status::STRING       AS status,
    ATTRIBUTES:trigger_type::STRING AS trigger_type,
    ATTRIBUTES:created::TIMESTAMP   AS created_at
FROM FLOWS
WHERE ATTRIBUTES:status::STRING = 'Live'
  AND ATTRIBUTES:archived::BOOLEAN = FALSE
ORDER BY ATTRIBUTES:name;

-- Flow count by trigger type
SELECT
    ATTRIBUTES:trigger_type::STRING AS trigger_type,
    COUNT(*) AS flow_count
FROM FLOWS
GROUP BY 1
ORDER BY 2 DESC;

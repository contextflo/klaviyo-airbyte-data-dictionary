-- Klaviyo: Event Queries
-- Prefix table names with your DATABASE.SCHEMA (e.g., ANALYTICS.KLAVIYO.EVENTS_DETAILED)

-- Event counts by metric name (EVENTS_DETAILED)
SELECT
    RELATIONSHIPS:metric:data:name::STRING AS metric_name,
    COUNT(*) AS event_count
FROM EVENTS_DETAILED
GROUP BY 1
ORDER BY 2 DESC;

-- Recent email opens for a specific campaign
SELECT
    DATETIME,
    ATTRIBUTES:event_properties:"Recipient Email Address"::STRING AS email,
    ATTRIBUTES:event_properties:"Subject"::STRING AS subject
FROM EVENTS_DETAILED
WHERE RELATIONSHIPS:metric:data:name::STRING = 'Opened Email'
  AND ATTRIBUTES:event_properties:"Campaign Name"::STRING ILIKE '%holiday%'
ORDER BY DATETIME DESC
LIMIT 100;

-- E-commerce events with product details
SELECT
    DATETIME,
    RELATIONSHIPS:metric:data:name::STRING AS event_type,
    ATTRIBUTES:event_properties:"product_title"::STRING AS product,
    ATTRIBUTES:event_properties:"price"::FLOAT AS price,
    ATTRIBUTES:event_properties:"quantity"::INT AS quantity
FROM EVENTS_DETAILED
WHERE RELATIONSHIPS:metric:data:name::STRING IN ('Placed Order', 'Started Checkout', 'Added to Cart')
ORDER BY DATETIME DESC
LIMIT 100;

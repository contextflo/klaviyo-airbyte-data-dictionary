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
-- Note: each event type stores product/value fields differently
SELECT
    DATETIME,
    RELATIONSHIPS:metric:data:name::STRING AS event_type,
    CASE RELATIONSHIPS:metric:data:name::STRING
        WHEN 'Ordered Product' THEN ATTRIBUTES:event_properties:"Name"::STRING
        WHEN 'Added to Cart'   THEN ATTRIBUTES:event_properties:"product_title"::STRING
        ELSE NULL
    END AS product_name,
    CASE RELATIONSHIPS:metric:data:name::STRING
        WHEN 'Added to Cart' THEN ATTRIBUTES:event_properties:"price"::FLOAT / 100
        ELSE ATTRIBUTES:event_properties:"$value"::FLOAT
    END AS value,
    CASE RELATIONSHIPS:metric:data:name::STRING
        WHEN 'Ordered Product' THEN ATTRIBUTES:event_properties:"Quantity"::INT
        WHEN 'Added to Cart'   THEN ATTRIBUTES:event_properties:"quantity"::INT
        ELSE ATTRIBUTES:event_properties:"Item Count"::INT
    END AS quantity
FROM EVENTS_DETAILED
WHERE RELATIONSHIPS:metric:data:name::STRING IN ('Placed Order', 'Checkout Started', 'Ordered Product', 'Added to Cart')
ORDER BY DATETIME DESC
LIMIT 100;

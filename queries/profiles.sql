-- Klaviyo: Profile Queries
-- Prefix table names with your DATABASE.SCHEMA (e.g., ANALYTICS.KLAVIYO.PROFILES)

-- Search profiles by email domain
SELECT
    ID,
    ATTRIBUTES:email::STRING       AS email,
    ATTRIBUTES:first_name::STRING  AS first_name,
    ATTRIBUTES:last_name::STRING   AS last_name,
    ATTRIBUTES:phone_number::STRING AS phone
FROM PROFILES
WHERE ATTRIBUTES:email::STRING ILIKE '%@gmail.com'
LIMIT 100;

-- Profiles with location data
SELECT
    ATTRIBUTES:email::STRING              AS email,
    ATTRIBUTES:location:city::STRING      AS city,
    ATTRIBUTES:location:region::STRING    AS state,
    ATTRIBUTES:location:country::STRING   AS country,
    ATTRIBUTES:location:timezone::STRING  AS timezone
FROM PROFILES
WHERE ATTRIBUTES:location:city IS NOT NULL;

-- High-value profiles by predictive CLV
SELECT
    ATTRIBUTES:email::STRING AS email,
    ATTRIBUTES:first_name::STRING AS first_name,
    ATTRIBUTES:last_name::STRING AS last_name,
    ATTRIBUTES:predictive_analytics:total_clv::FLOAT AS total_clv,
    ATTRIBUTES:predictive_analytics:historic_clv::FLOAT AS historic_clv,
    ATTRIBUTES:predictive_analytics:predicted_clv::FLOAT AS predicted_clv,
    ATTRIBUTES:predictive_analytics:average_order_value::FLOAT AS avg_order_value,
    ATTRIBUTES:predictive_analytics:churn_probability::FLOAT AS churn_prob,
    ATTRIBUTES:predictive_analytics:predicted_number_of_orders::FLOAT AS predicted_orders
FROM PROFILES
WHERE ATTRIBUTES:predictive_analytics:total_clv::FLOAT > 0
ORDER BY total_clv DESC
LIMIT 50;

-- Email subscription status
SELECT
    ATTRIBUTES:email::STRING AS email,
    ATTRIBUTES:subscriptions:email AS email_subscription,
    ATTRIBUTES:subscriptions:sms AS sms_subscription
FROM PROFILES
LIMIT 10;

-- Total globally excluded profiles
SELECT COUNT(*) AS total_exclusions
FROM GLOBAL_EXCLUSIONS;

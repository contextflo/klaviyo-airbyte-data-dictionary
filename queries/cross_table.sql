-- Klaviyo: Cross-Table Queries
-- Prefix table names with your DATABASE.SCHEMA (e.g., ANALYTICS.KLAVIYO.EVENTS_DETAILED)

-- Events joined to profiles (last 7 days)
SELECT
    e.DATETIME,
    e.RELATIONSHIPS:metric:data:name::STRING AS event_type,
    p.ATTRIBUTES:email::STRING AS email,
    p.ATTRIBUTES:first_name::STRING AS first_name
FROM EVENTS_DETAILED e
JOIN PROFILES p
  ON e.RELATIONSHIPS:profile:data:id::STRING = p.ID
WHERE e.DATETIME >= DATEADD(day, -7, CURRENT_TIMESTAMP())
LIMIT 100;

-- Campaign performance with campaign names (requires populated reporting tables)
SELECT
    c.ATTRIBUTES:name::STRING AS campaign_name,
    r.SEND_CHANNEL,
    r.STATISTICS:delivered::INT AS delivered,
    r.STATISTICS:open_rate::FLOAT AS open_rate,
    r.STATISTICS:click_rate::FLOAT AS click_rate,
    r.STATISTICS:conversion_value::FLOAT AS revenue
FROM CAMPAIGN_VALUES_REPORTS r
JOIN CAMPAIGNS c
  ON r.CAMPAIGN_ID = c.ID
ORDER BY r.STATISTICS:delivered DESC;

-- Flow performance with flow names (requires populated reporting tables)
-- STATISTICS fields are arrays; flatten then aggregate per flow
WITH flow_daily AS (
    SELECT
        r.FLOW_ID,
        r.STATISTICS:delivered[d.INDEX]::INT AS delivered,
        r.STATISTICS:opens[d.INDEX]::INT AS opens,
        r.STATISTICS:clicks[d.INDEX]::INT AS clicks,
        r.STATISTICS:conversions[d.INDEX]::INT AS conversions,
        r.STATISTICS:conversion_value[d.INDEX]::FLOAT AS revenue
    FROM FLOW_SERIES_REPORTS r,
        LATERAL FLATTEN(input => r.STATISTICS:delivered) d
)
SELECT
    f.ATTRIBUTES:name::STRING AS flow_name,
    f.ATTRIBUTES:trigger_type::STRING AS trigger_type,
    SUM(fd.delivered) AS total_delivered,
    SUM(fd.opens) AS total_opens,
    SUM(fd.clicks) AS total_clicks,
    SUM(fd.conversions) AS total_conversions,
    SUM(fd.revenue) AS total_revenue
FROM flow_daily fd
JOIN FLOWS f
  ON fd.FLOW_ID = f.ID
GROUP BY f.ATTRIBUTES:name::STRING, f.ATTRIBUTES:trigger_type::STRING
ORDER BY total_delivered DESC;

-- Lists used as campaign audiences with profile counts and campaign details
SELECT
    l.ATTRIBUTES:name::STRING AS list_name,
    l.ATTRIBUTES:profile_count::INT AS profile_count,
    c.ATTRIBUTES:name::STRING AS campaign_name,
    c.ATTRIBUTES:status::STRING AS campaign_status,
    c.ATTRIBUTES:send_time::TIMESTAMP AS send_time
FROM LISTS_DETAILED l
JOIN CAMPAIGNS c
  ON ARRAY_CONTAINS(l.ID::VARIANT, c.ATTRIBUTES:audiences:included)
ORDER BY c.ATTRIBUTES:send_time DESC;

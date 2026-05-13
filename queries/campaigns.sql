-- Klaviyo: Campaign Queries
-- Prefix table names with your DATABASE.SCHEMA (e.g., ANALYTICS.KLAVIYO.CAMPAIGNS)

-- All sent campaigns, most recent first
SELECT
    ID,
    ATTRIBUTES:name::STRING          AS campaign_name,
    ATTRIBUTES:status::STRING        AS status,
    ATTRIBUTES:channel::STRING       AS channel,
    ATTRIBUTES:send_time::TIMESTAMP  AS send_time
FROM CAMPAIGNS
WHERE ATTRIBUTES:status::STRING = 'Sent'
ORDER BY ATTRIBUTES:send_time DESC;

-- Campaigns by send strategy type
SELECT
    ATTRIBUTES:name::STRING                    AS campaign_name,
    ATTRIBUTES:send_strategy:method::STRING    AS send_method,
    ATTRIBUTES:send_strategy:datetime::STRING  AS scheduled_datetime,
    ATTRIBUTES:send_time::STRING               AS actual_send_time
FROM CAMPAIGNS
WHERE ATTRIBUTES:status::STRING = 'Sent';

-- Campaign audience breakdown
SELECT
    ID,
    ATTRIBUTES:name::STRING AS campaign_name,
    ATTRIBUTES:audiences:included AS included_audience_ids,
    ATTRIBUTES:audiences:excluded AS excluded_audience_ids,
    ARRAY_SIZE(ATTRIBUTES:audiences:included) AS num_included_audiences
FROM CAMPAIGNS;

-- Email campaigns with subject lines (CAMPAIGNS_DETAILED)
SELECT
    ID,
    ATTRIBUTES:name::STRING AS campaign_name,
    CAMPAIGN_MESSAGES[0]:attributes:definition:content:subject::STRING AS subject,
    CAMPAIGN_MESSAGES[0]:attributes:definition:content:from_email::STRING AS from_email,
    CAMPAIGN_MESSAGES[0]:attributes:definition:content:from_label::STRING AS from_label,
    ESTIMATED_RECIPIENT_COUNT
FROM CAMPAIGNS_DETAILED
WHERE CAMPAIGN_MESSAGES[0]:attributes:definition:channel::STRING = 'email'
ORDER BY ATTRIBUTES:send_time DESC;

-- SMS campaigns with message content (CAMPAIGNS_DETAILED)
SELECT
    ID,
    ATTRIBUTES:name::STRING AS campaign_name,
    CAMPAIGN_MESSAGES[0]:attributes:definition:content:body::STRING AS sms_body,
    CAMPAIGN_MESSAGES[0]:attributes:definition:content:media_url::STRING AS media_url,
    ESTIMATED_RECIPIENT_COUNT
FROM CAMPAIGNS_DETAILED
WHERE CAMPAIGN_MESSAGES[0]:attributes:definition:channel::STRING = 'sms';

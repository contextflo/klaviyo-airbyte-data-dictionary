-- Klaviyo: List Queries
-- Prefix table names with your DATABASE.SCHEMA (e.g., ANALYTICS.KLAVIYO.LISTS_DETAILED)

-- All lists with profile counts
SELECT
    ID,
    ATTRIBUTES:name::STRING          AS list_name,
    ATTRIBUTES:profile_count::INT    AS profile_count,
    ATTRIBUTES:opt_in_process::STRING AS opt_in_process,
    ATTRIBUTES:updated::TIMESTAMP    AS last_updated
FROM LISTS_DETAILED
ORDER BY ATTRIBUTES:profile_count DESC;

-- Lists used as campaign audiences
SELECT
    l.ATTRIBUTES:name::STRING AS list_name,
    l.ATTRIBUTES:profile_count::INT AS profile_count,
    COUNT(DISTINCT c.ID) AS campaigns_using_this_list
FROM LISTS_DETAILED l
JOIN CAMPAIGNS c
  ON ARRAY_CONTAINS(l.ID::VARIANT, c.ATTRIBUTES:audiences:included)
GROUP BY 1, 2
ORDER BY 3 DESC;

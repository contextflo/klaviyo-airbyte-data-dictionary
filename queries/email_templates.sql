-- Klaviyo: Email Template Queries
-- Prefix table names with your DATABASE.SCHEMA (e.g., ANALYTICS.KLAVIYO.EMAIL_TEMPLATES)

-- All templates, most recently updated first
SELECT
    ID,
    ATTRIBUTES:name::STRING       AS template_name,
    ATTRIBUTES:editor_type::STRING AS editor_type,
    ATTRIBUTES:updated::TIMESTAMP  AS last_updated
FROM EMAIL_TEMPLATES
ORDER BY ATTRIBUTES:updated DESC;

-- Search templates by name
SELECT ID, ATTRIBUTES:name::STRING AS template_name
FROM EMAIL_TEMPLATES
WHERE ATTRIBUTES:name::STRING ILIKE '%holiday%';

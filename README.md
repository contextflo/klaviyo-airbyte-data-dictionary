# Klaviyo Data Dictionary

Data dictionary for Klaviyo data ingested to Snowflake via the [Airbyte Klaviyo source connector](https://docs.airbyte.com/integrations/sources/klaviyo).

## Usage

All SQL examples use bare table names (e.g., `CAMPAIGNS`, `PROFILES`). Prefix with your Snowflake database and schema:

```sql
-- If your data lands in ANALYTICS.KLAVIYO:
SELECT * FROM ANALYTICS.KLAVIYO.CAMPAIGNS;
```

## Tables

| Table | Description |
|-------|-------------|
| [CAMPAIGNS](tables/campaigns.md) | Campaign metadata — name, status, audiences, send strategy, tracking |
| [CAMPAIGNS_DETAILED](tables/campaigns_detailed.md) | Campaigns enriched with full message content and estimated recipient counts |
| [EVENTS](tables/events.md) | Every tracked action — opens, clicks, orders, checkouts, custom events |
| [EVENTS_DETAILED](tables/events_detailed.md) | Events enriched with inline metric names in relationships |
| [FLOWS](tables/flows.md) | Automated flow definitions — welcome series, abandoned cart, post-purchase |
| [PROFILES](tables/profiles.md) | Full subscriber/contact database with location, subscriptions, predictive analytics |
| [GLOBAL_EXCLUSIONS](tables/global_exclusions.md) | Globally suppressed/unsubscribed profiles (same schema as PROFILES, minus predictive analytics) |
| [LISTS](tables/lists.md) | Subscriber list definitions |
| [LISTS_DETAILED](tables/lists_detailed.md) | Lists enriched with profile counts |
| [METRICS](tables/metrics.md) | Metric definitions — the catalog of event types Klaviyo tracks |
| [EMAIL_TEMPLATES](tables/email_templates.md) | Reusable email templates with HTML, plain text, and AMP content |
| [CAMPAIGN_VALUES_REPORTS](tables/campaign_values_reports.md) | Aggregated campaign performance metrics |
| [FLOW_SERIES_REPORTS](tables/flow_series_reports.md) | Daily time-series data for flow performance |

## Table Relationships

### Joins

| From | Join Key | To |
|------|----------|----|
| EVENTS | `RELATIONSHIPS:profile:data:id` | PROFILES`.ID` |
| EVENTS | `RELATIONSHIPS:metric:data:id` | METRICS`.ID` |
| CAMPAIGNS | `ATTRIBUTES:audiences:included` (array) | LISTS`.ID` |
| CAMPAIGN_VALUES_REPORTS | `CAMPAIGN_ID` | CAMPAIGNS`.ID` |
| CAMPAIGN_VALUES_REPORTS | `CONVERSION_METRIC_ID` | METRICS`.ID` |
| FLOW_SERIES_REPORTS | `FLOW_ID` | FLOWS`.ID` |
| FLOW_SERIES_REPORTS | `CONVERSION_METRIC_ID` | METRICS`.ID` |

### Enriched Variants (same rows, extra columns)

| Base Table | Enriched Table | What's Added |
|------------|----------------|--------------|
| CAMPAIGNS | CAMPAIGNS_DETAILED | `CAMPAIGN_MESSAGES` (full message content), `ESTIMATED_RECIPIENT_COUNT` |
| EVENTS | EVENTS_DETAILED | Inline metric `name` in the `metric` relationship |
| LISTS | LISTS_DETAILED | `profile_count` in ATTRIBUTES |
| PROFILES | GLOBAL_EXCLUSIONS | Filtered subset (suppressed profiles only, no `predictive_analytics`) |

## Airbyte Notes

- All tables include Airbyte metadata columns (`_AIRBYTE_RAW_ID`, `_AIRBYTE_EXTRACTED_AT`, `_AIRBYTE_META`, `_AIRBYTE_GENERATION_ID`). These are omitted from the table docs for brevity.
- Some fields are promoted to top-level Snowflake columns by Airbyte (e.g., `UPDATED`, `DATETIME`) while also remaining inside the `ATTRIBUTES` object.
- "Detailed" table variants (CAMPAIGNS_DETAILED, EVENTS_DETAILED, LISTS_DETAILED) use the single-resource API endpoint with `include` or `additional-fields` parameters to fetch enriched data.

## Queries

Pre-built query examples are in the [`queries/`](queries/) directory, organized by table. See [`queries/cross_table.sql`](queries/cross_table.sql) for joins across tables.

# GLOBAL_EXCLUSIONS

| | |
|---|---|
| **Klaviyo API Endpoint** | `GET /api/profiles` (with suppression filter) |
| **Ingestion** | Airbyte Klaviyo source connector → Snowflake |

## Overview

A filtered subset of [PROFILES](profiles.md) containing only profiles that have been globally suppressed or unsubscribed. These are people who should not receive any marketing communications.

The schema is identical to PROFILES with one exception: `predictive_analytics` is absent. This is likely because Airbyte uses a different API call for the global exclusions stream, or because Klaviyo does not compute predictive analytics for suppressed profiles.

## Snowflake Columns

Same as [PROFILES](profiles.md):

| Column | Type | Description |
|--------|------|-------------|
| `ID` | TEXT | Profile ID. Primary key. |
| `TYPE` | TEXT | Always `profile`. |
| `ATTRIBUTES` | OBJECT | Profile properties — same as PROFILES but without `predictive_analytics`. |
| `SEGMENTS` | OBJECT | Segment membership data. |
| `UPDATED` | TIMESTAMP_TZ | Promoted from `ATTRIBUTES.updated` by Airbyte. |
| `RELATIONSHIPS` | OBJECT | Links to lists, segments, push-tokens, and conversations. |
| `LINKS` | OBJECT | Self-referencing Klaviyo API URL. |

## Differences from PROFILES

| Aspect | PROFILES | GLOBAL_EXCLUSIONS |
|--------|----------|-------------------|
| `predictive_analytics` | Present | Absent |
| Attribute count | 17 keys | 16 keys |
| Population | All known profiles | Only suppressed/unsubscribed profiles |

For full attribute and relationship documentation, see [PROFILES](profiles.md).

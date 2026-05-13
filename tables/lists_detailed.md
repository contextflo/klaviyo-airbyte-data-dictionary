# LISTS_DETAILED

| | |
|---|---|
| **Klaviyo API Endpoint** | `GET /api/lists/{id}` (with `additional-fields[list]`) |
| **Ingestion** | Airbyte Klaviyo source connector → Snowflake |

## Overview

Enriched version of [LISTS](lists.md) that adds a `profile_count` field showing the number of profiles in each list. Fetched via the single-list API endpoint with the `additional-fields[list]` query parameter.

## Snowflake Columns

Same as [LISTS](lists.md).

## Additional Attribute

| Field | Type | Nullable | Description |
|-------|------|----------|-------------|
| `profile_count` | integer | no | Number of profiles currently in the list. Not part of the base OpenAPI schema — fetched via `additional-fields[list]`. |

This field is inside the `ATTRIBUTES` object alongside the base list fields (`name`, `created`, `updated`, `opt_in_process`).

For full column and relationship documentation, see [LISTS](lists.md).

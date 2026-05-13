# LISTS

| | |
|---|---|
| **Klaviyo API Endpoint** | `GET /api/lists` |
| **Ingestion** | Airbyte Klaviyo source connector → Snowflake |

## Overview

Subscriber list definitions. A list is a static collection of profiles used as campaign audiences or flow triggers. Lists are distinct from segments, which are dynamic and rule-based.

For lists enriched with profile counts, see [LISTS_DETAILED](lists_detailed.md).

## Snowflake Columns

| Column | Type | Description |
|--------|------|-------------|
| `ID` | TEXT | List ID. Primary key. Short alphanumeric string (e.g., `Y6nRLr`). |
| `TYPE` | TEXT | Always `list`. |
| `ATTRIBUTES` | OBJECT | List properties. See below. |
| `UPDATED` | TIMESTAMP_TZ | Promoted from `ATTRIBUTES.updated` by Airbyte. |
| `RELATIONSHIPS` | OBJECT | Links to profiles, tags, and flow-triggers. |
| `LINKS` | OBJECT | Self-referencing Klaviyo API URL. |

## ATTRIBUTES

| Field | Type | Nullable | Description |
|-------|------|----------|-------------|
| `name` | string | no | List name (e.g., "Newsletter Subscribers"). |
| `created` | string (ISO 8601) | no | When the list was created. |
| `updated` | string (ISO 8601) | no | When the list was last updated. |
| `opt_in_process` | string | no | Opt-in process: `double_opt_in` (subscriber must confirm via email) or `single_opt_in`. |

## RELATIONSHIPS

| Key | Description |
|-----|-------------|
| `profiles` | Profiles belonging to this list. Contains `links` for fetching list members. |
| `tags` | Array of `{type: "tag", id}` listing tags applied to this list. |
| `flow-triggers` | Flows triggered by this list (e.g., welcome series on "Added to List"). |

# FLOWS

| | |
|---|---|
| **Klaviyo API Endpoint** | `GET /api/flows` |
| **Ingestion** | Airbyte Klaviyo source connector → Snowflake |

## Overview

Klaviyo flow definitions. A flow is an automated sequence of messages (emails, SMS, push notifications) triggered by a specific event or condition — such as a subscriber joining a list, abandoning a cart, making a purchase, or reaching a date-based milestone. Each row represents one flow and its configuration metadata.

For flow performance metrics, see [FLOW_SERIES_REPORTS](flow_series_reports.md).

## Snowflake Columns

| Column | Type | Description |
|--------|------|-------------|
| `ID` | TEXT | Flow ID. Primary key. |
| `TYPE` | TEXT | Always `flow`. |
| `ATTRIBUTES` | OBJECT | Flow properties. See below. |
| `UPDATED` | TIMESTAMP_TZ | Promoted from `ATTRIBUTES.updated` by Airbyte. |
| `RELATIONSHIPS` | OBJECT | Links to flow-actions and tags. |
| `LINKS` | OBJECT | Self-referencing Klaviyo API URL. |

## ATTRIBUTES

| Field | Type | Nullable | Description |
|-------|------|----------|-------------|
| `name` | string | no | Flow name (e.g., "Welcome Series", "Abandoned Cart", "Post-Purchase"). |
| `status` | string | no | Current status: `Live`, `Draft`, or `Manual`. |
| `archived` | boolean | no | Whether the flow is archived. |
| `created` | string (ISO 8601) | no | When the flow was created. |
| `updated` | string (ISO 8601) | no | When the flow was last updated. |
| `trigger_type` | string | no | What triggers the flow. Values: `Added to List`, `Date Based`, `Low Inventory`, `Metric`, `Price Drop`, `Unconfigured`. |

## RELATIONSHIPS

| Key | Description |
|-----|-------------|
| `flow-actions` | Array of `{type: "flow-action", id}` listing the actions/steps in the flow. |
| `tags` | Array of `{type: "tag", id}` listing tags applied to this flow. |

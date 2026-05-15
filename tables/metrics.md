# METRICS

| | |
|---|---|
| **Klaviyo API Endpoint** | `GET /api/metrics` |
| **Ingestion** | Airbyte Klaviyo source connector → Snowflake |

## Overview

The catalog of event types that Klaviyo tracks. Each metric represents a distinct type of activity — "Opened Email", "Clicked Email", "Placed Order", "Checkout Started", or custom events from integrations (e.g., Shopify).

> **WARNING:** This table may not contain all event types for every brand. Some brands have incomplete metrics catalogs even though those events exist in EVENTS_DETAILED. For a complete list of event types, query EVENTS_DETAILED directly: `SELECT DISTINCT RELATIONSHIPS:metric:data:name::STRING FROM EVENTS_DETAILED`.

Metrics are referenced by:
- EVENTS / EVENTS_DETAILED via the `metric` relationship
- CAMPAIGN_VALUES_REPORTS / FLOW_SERIES_REPORTS via `CONVERSION_METRIC_ID`

## Snowflake Columns

| Column | Type | Description |
|--------|------|-------------|
| `ID` | TEXT | Metric ID. Primary key. Short alphanumeric string (e.g., `VataSe`). |
| `TYPE` | TEXT | Always `metric`. |
| `ATTRIBUTES` | OBJECT | Metric properties. See below. |
| `UPDATED` | TIMESTAMP_TZ | Promoted from `ATTRIBUTES.updated` by Airbyte. |
| `RELATIONSHIPS` | OBJECT | Links to flow-triggers. |
| `LINKS` | OBJECT | Self-referencing Klaviyo API URL. |

## ATTRIBUTES

| Field | Type | Nullable | Description |
|-------|------|----------|-------------|
| `name` | string | no | Metric name (e.g., "Opened Email", "Placed Order"). Human-readable label from the Klaviyo dashboard. |
| `created` | string (ISO 8601) | no | When the metric was created. |
| `updated` | string (ISO 8601) | no | When the metric was last updated. |
| `integration` | object | no | The integration that generates events for this metric (e.g., Klaviyo internal, Shopify, custom API). |

## RELATIONSHIPS

| Key | Description |
|-----|-------------|
| `flow-triggers` | Flows triggered by this metric (e.g., "Placed Order" triggering a post-purchase flow). |

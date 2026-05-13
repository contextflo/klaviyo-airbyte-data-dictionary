# EVENTS_DETAILED

| | |
|---|---|
| **Klaviyo API Endpoint** | `GET /api/events/{id}` (with includes) |
| **Ingestion** | Airbyte Klaviyo source connector → Snowflake |

## Overview

Enriched version of [EVENTS](events.md). Same columns and schema, but the `metric` relationship includes the metric's `name` field inline rather than just an ID reference.

In EVENTS: `RELATIONSHIPS:metric:data` → `{type: "metric", id: "VataSe"}`
In EVENTS_DETAILED: `RELATIONSHIPS:metric:data` → `{type: "metric", id: "VataSe", name: "Opened Email", ...}`

This lets you filter or group by metric name directly without joining to the METRICS table.

The Airbyte connector supports a lookback window for EVENTS_DETAILED to capture late-arriving data in incremental syncs.

## Snowflake Columns

Same as [EVENTS](events.md) — see that doc for full column, attribute, and event property details.

| Column | Type | Description |
|--------|------|-------------|
| `ID` | TEXT | Event ID. Primary key. |
| `TYPE` | TEXT | Always `event`. |
| `DATETIME` | TIMESTAMP_TZ | Event timestamp. |
| `ATTRIBUTES` | OBJECT | Event properties (timestamp, event_properties, datetime, uuid). |
| `RELATIONSHIPS` | OBJECT | Links to profile and metric (with inline metric name). |
| `LINKS` | OBJECT | Self-referencing Klaviyo API URL. |

## Enriched Metric Relationship

Access the inline metric name:

```sql
RELATIONSHIPS:metric:data:name::STRING  -- e.g., 'Opened Email'
```

This field is not available in the base EVENTS table.

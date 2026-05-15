# EVENTS

| | |
|---|---|
| **Klaviyo API Endpoint** | `GET /api/events` |
| **Ingestion** | Airbyte Klaviyo source connector → Snowflake |

## Overview

Every tracked action in Klaviyo — email opens, clicks, SMS receives, placed orders, started checkouts, and custom events — is recorded as an event. Events tie together a profile (who did it), a metric (what they did), and event properties (the details). This is typically the largest table in the schema.

For an enriched version with inline metric names, see [EVENTS_DETAILED](events_detailed.md).

> **NOTE:** This table does NOT include inline metric names in RELATIONSHIPS — only metric IDs. To filter/group by metric name, either join to METRICS table or use EVENTS_DETAILED instead which has the name field pre-populated. EVENTS_DETAILED is preferred for all analytical queries.

## Snowflake Columns

| Column | Type | Description |
|--------|------|-------------|
| `ID` | TEXT | Event ID. Primary key. |
| `TYPE` | TEXT | Always `event`. |
| `DATETIME` | TIMESTAMP_TZ | Event timestamp. Promoted from attributes by Airbyte. |
| `ATTRIBUTES` | OBJECT | Event properties. See below. |
| `RELATIONSHIPS` | OBJECT | Links to profile and metric. |
| `LINKS` | OBJECT | Self-referencing Klaviyo API URL. |

## ATTRIBUTES

| Field | Type | Nullable | Description |
|-------|------|----------|-------------|
| `timestamp` | integer | no | Event timestamp as Unix epoch seconds. |
| `event_properties` | object | no | Event-specific properties. Varies by event type. See below. |
| `datetime` | string (ISO 8601) | no | Event timestamp in ISO 8601 format. |
| `uuid` | string | no | Unique event identifier. Can be used as a pagination cursor. |

### Event Properties

The `event_properties` object varies by event type (metric). Common patterns:

**Email campaign events** (Opened Email, Received Email, Clicked Email, etc.):

| Key | Description |
|-----|-------------|
| `$campaign` | Campaign ID. |
| `$message` | Campaign message ID. |
| `$message_variation` | Variation ID (A/B tests). |
| `$event_id` | Unique event identifier. |
| `$group_ids` | Array of list/segment IDs the recipient belonged to. |
| `Campaign Name` | Human-readable campaign name. |
| `Subject` | Email subject line. |
| `Recipient Email Address` | Recipient's email. |
| `Email Domain` | Recipient email domain (e.g., `outlook.com`). |
| `Inbox Provider` | Inbox provider (e.g., `Hotmail / Outlook`). |
| `Message Type` | `campaign` or `flow`. |

**Click events** additionally contain:

| Key | Description |
|-----|-------------|
| `URL` | The URL that was clicked. |
| `Client Name` | Email client (e.g., `Chrome`, `Outlook`). |
| `Client OS` / `Client OS Family` / `Client Type` | Device and client details. |
| `Bot Click` | Whether the click was detected as a bot. |
| `machine_open` | Whether the open was machine-triggered. |

**E-commerce events** — each event type has different field names:

| Event | Product Name | Value | Quantity |
|-------|-------------|-------|----------|
| Placed Order | N/A (order-level, has `Items` array) | `$value` | `Item Count` |
| Checkout Started | N/A (order-level, has `Items` array) | `$value` | `Item Count` |
| Ordered Product | `Name` | `$value` | `Quantity` |
| Added to Cart | `product_title` | `price` (in cents, divide by 100) | `quantity` |

> **NOTE:** The event name is `Checkout Started`, not `Started Checkout`. Always verify event names against EVENTS_DETAILED rather than guessing.

Common fields across e-commerce events:

| Key | Description |
|-----|-------------|
| `product_id` / `variant_id` | Product and variant identifiers. |
| `sku` | Product SKU. |
| `url` / `image` / `featured_image` | Product links and images. |
| `vendor` / `product_type` | Product categorization. |
| `handle` | Product URL slug. |

## RELATIONSHIPS

| Key | Description |
|-----|-------------|
| `profile` | The profile who triggered the event. Contains `data.type` (`profile`) and `data.id`. |
| `metric` | The metric (event type). Contains `data.type` (`metric`) and `data.id`. |

## Discrepancies

**`attributions` relationship in OpenAPI spec but absent from live data.** The spec defines an `attributions` relationship, but Airbyte does not request it. This relationship may only be populated for specific event types.

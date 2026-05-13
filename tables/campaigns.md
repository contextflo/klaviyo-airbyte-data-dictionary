# CAMPAIGNS

| | |
|---|---|
| **Klaviyo API Endpoint** | `GET /api/campaigns` |
| **Ingestion** | Airbyte Klaviyo source connector → Snowflake |

## Overview

Each row represents a single marketing send — an email blast, SMS message, or mobile push notification — sent to one or more audiences. Contains core campaign metadata: name, status, audiences, send strategy, and tracking options.

For enriched data with full message content and recipient counts, see [CAMPAIGNS_DETAILED](campaigns_detailed.md).

## Snowflake Columns

| Column | Type | Description |
|--------|------|-------------|
| `ID` | TEXT | Campaign ID. Primary key. |
| `TYPE` | TEXT | Always `campaign`. |
| `ATTRIBUTES` | OBJECT | Campaign properties. See below. |
| `UPDATED_AT` | TIMESTAMP_TZ | Promoted from `ATTRIBUTES.updated_at` by Airbyte. |
| `RELATIONSHIPS` | OBJECT | Links to campaign-messages and tags. |
| `LINKS` | OBJECT | Self-referencing Klaviyo API URL. |

## ATTRIBUTES

| Field | Type | Nullable | Description |
|-------|------|----------|-------------|
| `name` | string | no | Campaign name. |
| `status` | string | no | Current status. See Status Values below. |
| `archived` | boolean | no | Whether the campaign is archived. |
| `channel` | string | no | Send channel (`email`, `sms`). Injected by Airbyte — not in the Klaviyo OpenAPI spec. See Discrepancies. |
| `audiences` | object | no | Target audiences. Contains `included` (array of list/segment IDs) and `excluded` (array, nullable). |
| `send_options` | object | no | Send options. Contains `use_smart_sending` (boolean, nullable) and optionally `ignore_unsubscribes`. |
| `tracking_options` | object | yes | Tracking settings. Structure varies by channel. See Tracking Options. |
| `send_strategy` | object | no | How the campaign is sent. See Send Strategy. |
| `created_at` | string (ISO 8601) | no | When the campaign was created. |
| `scheduled_at` | string (ISO 8601) | yes | When scheduled for sending. Null if not scheduled. |
| `updated_at` | string (ISO 8601) | no | When last updated. |
| `send_time` | string (ISO 8601) | yes | When the campaign was or will be sent. Null if not yet scheduled. |

### Status Values

`Adding Recipients`, `Cancelled`, `Cancelled: Account Disabled`, `Cancelled: Billing Limit`, `Cancelled: Internal Error`, `Cancelled: Misconfigured`, `Cancelled: No Recipients`, `Cancelled: Smart Sending`, `Draft`, `Preparing to schedule`, `Preparing to send`, `Queued without Recipients`, `Scheduled`, `Sending`, `Sending Segments`, `Sent`, `Unknown`, `Variations Sent`

### Tracking Options

**Email campaigns:**

| Field | Type | Description |
|-------|------|-------------|
| `add_tracking_params` | boolean (nullable) | Whether custom tracking parameters are used. |
| `custom_tracking_params` | array (nullable) | Custom tracking parameter objects (`{name, value}` or `{name, type: "dynamic", value}`). |
| `is_tracking_clicks` | boolean (nullable) | Whether click events are tracked. |
| `is_tracking_opens` | boolean (nullable) | Whether open events are tracked. |

**SMS campaigns:** Only `add_tracking_params` and `custom_tracking_params` are present.

### Send Strategy

The `method` field determines which other fields are present:

| `method` | Fields | Description |
|----------|--------|-------------|
| `static` | `datetime`, `options.is_local`, `options.send_past_recipients_immediately` | Send at a specific time. If `is_local` is true, time is per-recipient timezone. |
| `smart_send_time` | `date` | Send at each recipient's optimal time on the given date. |
| `throttled` | `datetime`, `throttle_percentage` (10–50, percent per hour) | Gradually send over time. |
| `immediate` | — | Send immediately. |
| `ab_test_campaign` | — | A/B test campaign. |
| `unsupported` | — | Legacy send strategy. |

## RELATIONSHIPS

| Key | Description |
|-----|-------------|
| `campaign-messages` | Array of `{type: "campaign-message", id}` listing messages in this campaign. |
| `tags` | Array of `{type: "tag", id}` listing tags applied to this campaign. |

## Discrepancies

**`channel` field present in CAMPAIGNS but absent from OpenAPI spec and CAMPAIGNS_DETAILED.** The Airbyte connector injects this field based on the channel filter used when calling `GET /api/campaigns`. If you need the channel from CAMPAIGNS_DETAILED, extract it from the message definition: `CAMPAIGN_MESSAGES[0]:attributes:definition:channel::STRING`.

# CAMPAIGNS_DETAILED

| | |
|---|---|
| **Klaviyo API Endpoint** | `GET /api/campaigns/{id}` (with includes) |
| **Ingestion** | Airbyte Klaviyo source connector → Snowflake |

## Overview

Enriched version of [CAMPAIGNS](campaigns.md) that adds full message content (subject lines, sender info, SMS body) and estimated recipient counts. Uses the single-campaign API endpoint with `include=campaign-messages`.

Has all the same columns as CAMPAIGNS (see that doc for ATTRIBUTES, RELATIONSHIPS, etc.) plus the columns below.

## Additional Columns

| Column | Type | Description |
|--------|------|-------------|
| `CAMPAIGN_MESSAGES` | ARRAY | Array of full campaign message objects. See Message Structure. |
| `ESTIMATED_RECIPIENT_COUNT` | NUMBER | Estimated number of recipients. |

## CAMPAIGN_MESSAGES

Each element in the array is a campaign message object. A campaign typically has one message but may have more for multi-channel or A/B test campaigns.

### Message Structure

| Field | Type | Description |
|-------|------|-------------|
| `id` | string | Message ID. |
| `type` | string | Always `campaign-message`. |
| `attributes` | object | Message properties. See below. |
| `relationships` | object | Links to parent `campaign`, associated `template`, and `image`. |

### Message Attributes

| Field | Type | Description |
|-------|------|-------------|
| `definition` | object (nullable) | Channel-specific message definition. See below. |
| `send_times` | array (nullable) | Send time objects with `datetime` and `is_local` (boolean). |
| `created_at` | string (nullable) | When the message was created. |
| `updated_at` | string (nullable) | When the message was last updated. |

### Email Definition (`definition.channel = "email"`)

| Field | Type | Description |
|-------|------|-------------|
| `channel` | string | `"email"` |
| `label` | string (nullable) | Internal name on the message. |
| `content.subject` | string (nullable) | Email subject line. |
| `content.preview_text` | string (nullable) | Inbox preview text. |
| `content.from_email` | string (nullable) | Sender email address. |
| `content.from_label` | string (nullable) | Sender display name. |
| `content.reply_to_email` | string (nullable) | Reply-to address. |
| `content.cc_email` | string (nullable) | CC address. |
| `content.bcc_email` | string (nullable) | BCC address. |

### SMS Definition (`definition.channel = "sms"`)

| Field | Type | Description |
|-------|------|-------------|
| `channel` | string | `"sms"` |
| `content.body` | string (nullable) | SMS message body. |
| `content.media_url` | string (nullable) | MMS media URL. |
| `render_options.shorten_links` | boolean (nullable) | Whether to shorten URLs. |
| `render_options.add_org_prefix` | boolean (nullable) | Whether to add org prefix. |
| `render_options.add_info_link` | boolean (nullable) | Whether to add info link. |
| `render_options.add_opt_out_language` | boolean (nullable) | Whether to add opt-out language. |

### Mobile Push — Standard (`definition.channel = "mobile_push"`, `notification_type = "standard"`)

| Field | Type | Description |
|-------|------|-------------|
| `channel` | string | `"mobile_push"` |
| `notification_type` | string | `"standard"` |
| `content.title` | string (nullable) | Push title. |
| `content.body` | string (nullable) | Push body. |
| `content.dynamic_image` | string (nullable) | Dynamic image URL. |
| `content.action_buttons` | array (nullable) | Action buttons with `label`, `action_type`, `position`, `url`. |
| `kv_pairs` | object (nullable) | Key-value pairs sent with the notification. |
| `options.on_open` | object (nullable) | Open behavior: `{type: "open_app"}` or `{type: "deep_link", ios_deep_link, android_deep_link}`. |
| `options.badge` | object (nullable) | iOS badge settings. |
| `options.play_sound` | boolean (nullable) | Whether to play a sound (iOS). |

### Mobile Push — Silent (`notification_type = "silent"`)

| Field | Type | Description |
|-------|------|-------------|
| `channel` | string | `"mobile_push"` |
| `notification_type` | string | `"silent"` |
| `kv_pairs` | object (nullable) | Key-value pairs sent with the notification. |

## Discrepancies

**`channel` field absent from CAMPAIGNS_DETAILED.** Unlike CAMPAIGNS, this table does not have a top-level `channel` attribute. Extract it from the message definition instead: `CAMPAIGN_MESSAGES[0]:attributes:definition:channel::STRING`.

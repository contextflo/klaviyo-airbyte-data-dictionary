# CAMPAIGN_VALUES_REPORTS

| | |
|---|---|
| **Klaviyo API Endpoint** | `POST /api/campaign-values-reports/` |
| **Ingestion** | Airbyte Klaviyo source connector → Snowflake |

## Overview

Aggregated campaign performance metrics — opens, clicks, conversions, revenue, etc. Each row represents performance data for a specific campaign, message, channel, and conversion metric combination.

> **NOTE:** This table requires `conversion_metric_id` to be configured in the Airbyte Klaviyo source connector. Without it, the table will have 0 rows. As of May 2026, only Heirloom Coffee has data populated. For other brands, derive campaign performance from EVENTS_DETAILED by counting Received/Opened/Clicked Email events.

This table may be empty if the Airbyte connection has not been configured with conversion metric IDs for this reporting stream. The reporting endpoints have strict rate limits (1 req/sec burst, 2 req/min steady, 225 req/day).

## Snowflake Columns

| Column | Type | Description |
|--------|------|-------------|
| `DATE` | TIMESTAMP_TZ | Report date. |
| `CAMPAIGN_ID` | TEXT | Campaign this row belongs to. Joins to `CAMPAIGNS.ID`. |
| `CAMPAIGN_MESSAGE_ID` | TEXT | Specific message within the campaign. |
| `SEND_CHANNEL` | TEXT | Send channel (e.g., `email`, `sms`). |
| `CONVERSION_METRIC_ID` | TEXT | Conversion metric used for conversion stats. Joins to `METRICS.ID`. |
| `STATISTICS` | OBJECT | Performance metrics. See Available Statistics. |
| `GROUPINGS` | OBJECT | Grouping dimensions for this row. |

## Available Statistics

The `STATISTICS` object contains whichever metrics were requested during sync:

**Delivery:** `recipients`, `delivered`, `delivery_rate`, `bounced`, `bounced_or_failed`, `bounced_or_failed_rate`, `failed`, `failed_rate`

**Engagement:** `opens`, `opens_unique`, `open_rate`, `clicks`, `clicks_unique`, `click_rate`, `click_to_open_rate`

**Unsubscribe:** `unsubscribes`, `unsubscribe_uniques`, `unsubscribe_rate`, `spam_complaints`, `spam_complaint_rate`

**Conversion:** `conversions`, `conversion_uniques`, `conversion_rate`, `conversion_value`, `average_order_value`, `revenue_per_recipient`

**SMS-specific:** `text_message_credit_usage_amount`, `text_message_spend`, `text_message_roi`, `message_segment_count_sum`

## Grouping Dimensions

`campaign_id`, `campaign_message_id`, `campaign_message_name`, `group`, `group_name`, `send_channel`, `tag_id`, `tag_name`, `text_message_format`, `variation`, `variation_name`

## Timeframe Keys

Predefined: `today`, `yesterday`, `last_7_days`, `last_30_days`, `last_90_days`, `last_3_months`, `last_12_months`, `last_365_days`, `last_month`, `last_week`, `last_year`, `this_month`, `this_week`, `this_year`. Custom timeframes with explicit start/end dates are also supported (max 1 year).

## Setup

To populate this table, configure the Airbyte Klaviyo source with conversion metric IDs (find them in the METRICS table) and enable the Campaign Values Reports stream.

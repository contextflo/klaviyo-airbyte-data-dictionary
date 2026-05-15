# FLOW_SERIES_REPORTS

| | |
|---|---|
| **Klaviyo API Endpoint** | `POST /api/flow-series-reports/` |
| **Ingestion** | Airbyte Klaviyo source connector → Snowflake |

## Overview

Aggregated flow performance data. Each row contains ARRAYS of daily values within STATISTICS (one element per day in the reporting window) for a specific flow, message, and channel combination. Use LATERAL FLATTEN to extract per-day values.

This table may be empty if the Airbyte connection has not been configured with conversion metric IDs for this reporting stream. The reporting endpoints have strict rate limits (1 req/sec burst, 2 req/min steady, 225 req/day).

## Snowflake Columns

| Column | Type | Description |
|--------|------|-------------|
| `DATE` | TIMESTAMP_TZ | Date for this data point. |
| `FLOW_ID` | TEXT | Flow this row belongs to. Joins to `FLOWS.ID`. |
| `FLOW_MESSAGE_ID` | TEXT | Specific message within the flow. |
| `SEND_CHANNEL` | TEXT | Send channel (e.g., `email`, `sms`). |
| `CONVERSION_METRIC_ID` | TEXT | Conversion metric used for conversion stats. Joins to `METRICS.ID`. |
| `STATISTICS` | OBJECT | Performance metrics. **All values are ARRAYS of daily values**, not scalars. See Available Statistics. |
| `GROUPINGS` | OBJECT | Grouping dimensions for this row. Fields may be NULL depending on Airbyte config; join to FLOWS table for flow names. |

## Available Statistics

> **CRITICAL:** All metric values are ARRAYS of daily values (one element per day in the reporting window), not scalar numbers. Use `LATERAL FLATTEN(input => r.STATISTICS:delivered) d` to explode, then index other arrays at `d.INDEX`. Do not cast directly to INT/FLOAT — it will fail.

Same set as [CAMPAIGN_VALUES_REPORTS](campaign_values_reports.md):

**Delivery:** `recipients`, `delivered`, `delivery_rate`, `bounced`, `bounced_or_failed`, `bounced_or_failed_rate`, `failed`, `failed_rate`

**Engagement:** `opens`, `opens_unique`, `open_rate`, `clicks`, `clicks_unique`, `click_rate`, `click_to_open_rate`

**Unsubscribe:** `unsubscribes`, `unsubscribe_uniques`, `unsubscribe_rate`, `spam_complaints`, `spam_complaint_rate`

**Conversion:** `conversions`, `conversion_uniques`, `conversion_rate`, `conversion_value`, `average_order_value`, `revenue_per_recipient`

**SMS-specific:** `text_message_credit_usage_amount`, `text_message_spend`, `text_message_roi`, `message_segment_count_sum`

## Grouping Dimensions

`flow_id`, `flow_message_id`, `flow_message_name`, `flow_name`, `send_channel`, `tag_id`, `tag_name`, `text_message_format`, `variation`, `variation_name`

## Intervals

Supports an `interval` parameter for time-series aggregation: `hourly`, `daily`, `weekly`, `monthly`.

## Timeframe Keys

Same as [CAMPAIGN_VALUES_REPORTS](campaign_values_reports.md).

## Setup

To populate this table, configure the Airbyte Klaviyo source with conversion metric IDs (find them in the METRICS table) and enable the Flow Series Reports stream.

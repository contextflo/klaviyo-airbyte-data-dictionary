# PROFILES

| | |
|---|---|
| **Klaviyo API Endpoint** | `GET /api/profiles` |
| **Ingestion** | Airbyte Klaviyo source connector → Snowflake |

## Overview

The full subscriber and contact database — every known person in your Klaviyo account. Includes contact info, location, custom properties, subscription status, and predictive analytics.

For globally suppressed/unsubscribed profiles, see [GLOBAL_EXCLUSIONS](global_exclusions.md) (same schema minus predictive analytics).

## Snowflake Columns

| Column | Type | Description |
|--------|------|-------------|
| `ID` | TEXT | Profile ID. Primary key. |
| `TYPE` | TEXT | Always `profile`. |
| `ATTRIBUTES` | OBJECT | Profile properties. See below. |
| `SEGMENTS` | OBJECT | Segment membership data. Present as a top-level column. |
| `UPDATED` | TIMESTAMP_TZ | Promoted from `ATTRIBUTES.updated` by Airbyte. |
| `RELATIONSHIPS` | OBJECT | Links to lists, segments, push-tokens, and conversations. |
| `LINKS` | OBJECT | Self-referencing Klaviyo API URL. |

## ATTRIBUTES

### Core Fields

| Field | Type | Nullable | Description |
|-------|------|----------|-------------|
| `email` | string | yes | Email address. |
| `phone_number` | string | yes | Phone number in E.164 format (e.g., `+14155551234`). |
| `external_id` | string | yes | ID from an external system (e.g., Shopify customer ID, CRM ID). |
| `first_name` | string | yes | First name. |
| `last_name` | string | yes | Last name. |
| `organization` | string | yes | Company or organization. |
| `locale` | string | yes | Locale in IETF BCP 47 format (e.g., `en-US`). |
| `title` | string | yes | Job title. |
| `image` | string | yes | URL of profile image. |
| `created` | string (ISO 8601) | no | When the profile was created. |
| `updated` | string (ISO 8601) | no | When the profile was last updated. |
| `last_event_date` | string (ISO 8601) | yes | Most recent event that updated the profile. |
| `location` | object | yes | Geographic and address data. See below. |
| `properties` | object | yes | Custom key/value properties. Contents vary by Klaviyo configuration and integrations. |

### Additional Fields (Airbyte `additional-fields[profile]`)

These are fetched by the Airbyte connector using the `additional-fields[profile]` query parameter. Not part of the base OpenAPI response.

| Field | Type | Description |
|-------|------|-------------|
| `anonymous_id` | string | Anonymous identifier from client-side tracking before profile identification. |
| `subscriptions` | object | Subscription status across channels. See Subscriptions. |
| `predictive_analytics` | object | Klaviyo's ML-derived predictive metrics. See Predictive Analytics. |

### location

| Field | Type | Description |
|-------|------|-------------|
| `address1` | string | Street address line 1. |
| `address2` | string | Street address line 2. |
| `city` | string | City. |
| `country` | string | Country. |
| `latitude` | number | Latitude (4 decimal places). |
| `longitude` | number | Longitude (4 decimal places). |
| `region` | string | State or province. |
| `zip` | string | Zip or postal code. |
| `timezone` | string | IANA timezone (e.g., `America/Chicago`). |
| `ip` | string | IP address. |

### subscriptions

| Key | Description |
|-----|-------------|
| `email` | Email subscription status — consent, opt-in method, suppressions. |
| `sms` | SMS subscription status. |
| `mobile_push` | Mobile push subscription status. |
| `whatsapp` | WhatsApp subscription status. |

### predictive_analytics

> **WARNING:** Most profiles have the `predictive_analytics` object present but with JSON `null` values inside. Only profiles with sufficient purchase history have populated values. In Snowflake, a JSON field set to `null` passes `IS NOT NULL` checks because the key exists. Use `ATTRIBUTES:predictive_analytics:total_clv::FLOAT > 0` to filter for profiles with actual predictions.

| Field | Type | Description |
|-------|------|-------------|
| `historic_clv` | number | Historical customer lifetime value. |
| `predicted_clv` | number | Predicted future CLV. |
| `total_clv` | number | Total CLV (historic + predicted). |
| `historic_number_of_orders` | number | Total past orders. |
| `predicted_number_of_orders` | number | Predicted future orders. |
| `average_days_between_orders` | number | Average days between orders. |
| `average_order_value` | number | Average order value. |
| `churn_probability` | number | Churn probability (0–1). |
| `expected_date_of_next_order` | string | Predicted next order date. |
| `ranked_channel_affinity` | array | Ranked preferred communication channels. |

## RELATIONSHIPS

| Key | Description |
|-----|-------------|
| `lists` | Lists the profile belongs to. Array of `{type: "list", id}`. |
| `segments` | Segments the profile belongs to. |
| `push-tokens` | Push tokens associated with the profile. |
| `conversation` | Conversation associated with the profile. Present in live data but not in the base OpenAPI spec. |

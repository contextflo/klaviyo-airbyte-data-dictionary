# EMAIL_TEMPLATES

| | |
|---|---|
| **Klaviyo API Endpoint** | `GET /api/templates` |
| **Ingestion** | Airbyte Klaviyo source connector → Snowflake |

## Overview

Reusable email templates from Klaviyo. Contains the HTML, plain text, and optional AMP versions of email content. Templates are referenced by campaign messages and flow messages when sending.

## Snowflake Columns

| Column | Type | Description |
|--------|------|-------------|
| `ID` | TEXT | Template ID. Primary key. |
| `TYPE` | TEXT | Always `template`. |
| `ATTRIBUTES` | OBJECT | Template properties. See below. |
| `UPDATED` | TIMESTAMP_TZ | Promoted from `ATTRIBUTES.updated` by Airbyte. |
| `LINKS` | OBJECT | Self-referencing Klaviyo API URL. |

## ATTRIBUTES

| Field | Type | Nullable | Description |
|-------|------|----------|-------------|
| `name` | string | no | Template name. |
| `editor_type` | string | no | Editor used to create the template: `SYSTEM_DRAGGABLE` (drag-and-drop) or `SIMPLE` (rich text/HTML). |
| `html` | string | no | Full rendered HTML of the template. |
| `text` | string | no | Plain text version. |
| `amp` | string | yes | AMP version. Null if AMP Email is not enabled. |
| `created` | string (ISO 8601) | no | When the template was created. |
| `updated` | string (ISO 8601) | no | When the template was last updated. |

## Relationships

None. Templates are referenced by campaign messages and flow messages via the `template` relationship on those objects.

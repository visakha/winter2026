-- Snowflake DDL for the MDM schemas (live export from the mock 2026-12-31, database names removed).
-- Timestamps TIMESTAMP_TZ(0) (whole seconds, America/Chicago defaults); calendar dates DATE.
-- WARNING: every object is DROPPED (DROP ... IF EXISTS) and recreated: existing data and grants are lost.
SET TARGET_DB = 'DPMAS';  -- the only line to change (Muse mock = MDM_MOCK_DEV)
USE DATABASE IDENTIFIER($TARGET_DB);
CREATE SCHEMA IF NOT EXISTS MDM_MOCK_DATA;  -- mock source tables (TTF + TKDS/ECI), masked/synthetic only
CREATE SCHEMA IF NOT EXISTS MDM_LDG;
CREATE SCHEMA IF NOT EXISTS MDM_STG;
CREATE SCHEMA IF NOT EXISTS MDM_IGR;
CREATE SCHEMA IF NOT EXISTS MDM_EGR;
CREATE SCHEMA IF NOT EXISTS MDM_OPS;

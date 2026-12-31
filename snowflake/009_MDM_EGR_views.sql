-- Snowflake DDL for the MDM schemas (live export from the mock 2026-12-31, database names removed).
-- Timestamps TIMESTAMP_TZ(0) (whole seconds, America/Chicago defaults); calendar dates DATE.
-- WARNING: every object is DROPPED (DROP ... IF EXISTS) and recreated: existing data and grants are lost.
SET TARGET_DB = 'DPMAS';  -- the only line to change (Muse mock = MDM_MOCK_DEV)
USE DATABASE IDENTIFIER($TARGET_DB);
USE SCHEMA MDM_EGR;

DROP VIEW IF EXISTS MEMBER_XREF;
create or replace view MEMBER_XREF COPY GRANTS (
	BUSINESS_ID,
	SRC_SYSTEM,
	SRC_PKEY,
	SRC_RECORD_STATE,
	ETL_LOAD_DTM
) as
  SELECT BUSINESS_ID, SRC_SYSTEM, SRC_PKEY, RECORD_STATE AS SRC_RECORD_STATE, ETL_LOAD_DTM
  FROM MDM_EGR.SRC_MEMBER;

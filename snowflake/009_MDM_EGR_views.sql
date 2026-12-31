-- Live DDL exported from Snowflake MDM_MOCK_DEV on 2026-12-31. Timestamps TIMESTAMP_TZ(0) (whole seconds,
-- America/Chicago defaults); calendar dates DATE. WARNING: 'create or replace TABLE' drops existing data.
USE SCHEMA MDM_MOCK_DEV.MDM_EGR;

create or replace view MEMBER_XREF(
	BUSINESS_ID,
	SRC_SYSTEM,
	SRC_PKEY,
	SRC_RECORD_STATE,
	ETL_LOAD_DTM
) as
  SELECT BUSINESS_ID, SRC_SYSTEM, SRC_PKEY, RECORD_STATE AS SRC_RECORD_STATE, ETL_LOAD_DTM
  FROM MDM_MOCK_DEV.MDM_EGR.SRC_MEMBER;

-- Snowflake DDL for the MDM schemas (live export from the mock 2026-12-31, database names removed).
-- Timestamps TIMESTAMP_TZ(0) (whole seconds, America/Chicago defaults); calendar dates DATE.
-- WARNING: 'create or replace TABLE' drops existing data.
SET TARGET_DB = 'DPMAS';  -- the only line to change (Muse mock = MDM_MOCK_DEV)
USE DATABASE IDENTIFIER($TARGET_DB);
USE SCHEMA MDM_OPS;

create or replace TABLE EVT_PROCESSED (
	EVENT_DOC_ID VARCHAR(100) NOT NULL COMMENT 'EVT_MEMBER.EVENT_DOC_ID (Business 360 Events _id)',
	EVENT_MS NUMBER(38,0) COMMENT 'EVT_MEMBER.EVENT_TS, epoch milliseconds',
	EVENT_TYPE VARCHAR(40) COMMENT 'eventType, e.g. MASTER_UPDATED, MASTER_MERGED',
	IMPLIED_OPERATION VARCHAR(20) COMMENT 'impliedOperation: UPDATE, MERGE, UNMERGE, ...',
	BUSINESS_ID VARCHAR(255) COMMENT 'top-level businessId (master)',
	CHILD_DELETES NUMBER(10,0) COMMENT 'child _id DELETED diffs used (UPDATE events only)',
	CHILD_CREATES NUMBER(10,0) COMMENT 'child _id CREATED diffs used (UPDATE events only)',
	NOTE VARCHAR(500),
	PROCESSED_AT TIMESTAMP_TZ(0) NOT NULL COMMENT 'SP_EVT_LOAD call, Central wall clock',
	constraint PK_EVT_PROCESSED primary key (EVENT_DOC_ID)
)COMMENT='Business events already handled by SP_EVT_LOAD (R1, 2026-12-25). Rows are never deleted.'
;

create or replace TABLE UI_ACTION_LOG (
	ACTION_ID VARCHAR(36) NOT NULL,
	ACTION_TYPE VARCHAR(16) NOT NULL,
	TARGET VARCHAR(300) NOT NULL,
	PARAMS VARCHAR(1000),
	STARTED_AT TIMESTAMP_TZ(0) NOT NULL,
	ENDED_AT TIMESTAMP_TZ(0),
	DURATION_MS NUMBER(18,0),
	ROWS_AFFECTED NUMBER(18,0),
	STATUS VARCHAR(16) NOT NULL,
	EXTERNAL_ID VARCHAR(100),
	USER_NAME VARCHAR(100),
	ERROR_TEXT VARCHAR(4000),
	DETAIL VARCHAR(4000),
	constraint PK_UI_ACTION_LOG primary key (ACTION_ID)
);

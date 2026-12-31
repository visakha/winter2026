-- Snowflake DDL for the MDM schemas (live export from the mock 2026-12-31, database names removed).
-- Timestamps TIMESTAMP_TZ(0) (whole seconds, America/Chicago defaults); calendar dates DATE.
-- WARNING: every object is DROPPED (DROP ... IF EXISTS) and recreated: existing data and grants are lost.
SET TARGET_DB = 'DPMAS';  -- the only line to change (Muse mock = MDM_MOCK_DEV)
USE DATABASE IDENTIFIER($TARGET_DB);
USE SCHEMA MDM_IGR;

DROP TABLE IF EXISTS ALTERNATE_ID;
create or replace TABLE ALTERNATE_ID (
	SRC_SYSTEM VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourceSystem internal ID (ttf, eci)',
	SRC_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourcePKey of the source record',
	ROW_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: source primary key of the Alternate Id row',
	SRC_LAST_UPDATE_DTM TIMESTAMP_TZ(0) COMMENT 'Not in BE: system sourceLastUpdateDate of the row',
	ALT_ID_TYP VARCHAR(255) COMMENT 'BE alt_id_typ: Alt id Type; lookup code from rdm.value.be.ent_hhs_member_alt_id_type; mandatory in BE',
	ALT_ID_VALUE VARCHAR(100) COMMENT 'BE alt_id_value: Alt id Value; mandatory in BE',
	ISSUING_AUTHORITY_NM VARCHAR(255) COMMENT 'BE issuing_authority_nm: Issuing Authority; lookup code from rdm.value.be.ent_hhs_member_alt_id_issue_authority',
	ISSUE_STATUS_CODE VARCHAR(50) COMMENT 'BE issue_status_code: Issue Status Code',
	CV_IND NUMBER(19,0) COMMENT 'BE cv_ind: CV Ind',
	ETL_LOAD_DTM TIMESTAMP_TZ(0) DEFAULT CAST(CONVERT_TIMEZONE('America/Chicago', CAST(CURRENT_TIMESTAMP() AS TIMESTAMP_TZ(9))) AS TIMESTAMP_TZ(0)) COMMENT 'Not in BE: row load time',
	IGR_ACTION VARCHAR(10) COMMENT 'INSERT|UPDATE|REACTIVATE|DELETE - set by the staging proc; DELETE rows go to FEP delete',
	constraint MDM_IGR_ALTERNATE_ID_PK primary key (SRC_SYSTEM, SRC_PKEY, ROW_PKEY)
)COMMENT='Alternate Id group (alternate_id), ingress'
;

DROP TABLE IF EXISTS ALTERNATE_NAME;
create or replace TABLE ALTERNATE_NAME (
	SRC_SYSTEM VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourceSystem internal ID (ttf, eci)',
	SRC_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourcePKey of the source record',
	ROW_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: source primary key of the Alternate name row',
	SRC_LAST_UPDATE_DTM TIMESTAMP_TZ(0) COMMENT 'Not in BE: system sourceLastUpdateDate of the row',
	ALTERNATE_NAME VARCHAR(255) COMMENT 'BE alternate_name: Alternate name',
	ETL_LOAD_DTM TIMESTAMP_TZ(0) DEFAULT CAST(CONVERT_TIMEZONE('America/Chicago', CAST(CURRENT_TIMESTAMP() AS TIMESTAMP_TZ(9))) AS TIMESTAMP_TZ(0)) COMMENT 'Not in BE: row load time',
	IGR_ACTION VARCHAR(10) COMMENT 'INSERT|UPDATE|REACTIVATE|DELETE - set by the staging proc; DELETE rows go to FEP delete',
	constraint MDM_IGR_ALTERNATE_NAME_PK primary key (SRC_SYSTEM, SRC_PKEY, ROW_PKEY)
)COMMENT='Alternate name group (alternate_name), ingress'
;

DROP TABLE IF EXISTS EMAIL;
create or replace TABLE EMAIL (
	SRC_SYSTEM VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourceSystem internal ID (ttf, eci)',
	SRC_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourcePKey of the source record',
	ROW_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: source primary key of the Email row',
	SRC_LAST_UPDATE_DTM TIMESTAMP_TZ(0) COMMENT 'Not in BE: system sourceLastUpdateDate of the row',
	EMAIL VARCHAR(100) COMMENT 'BE email: Email Address; mandatory in BE',
	IS_ACTIVE BOOLEAN COMMENT 'BE is_active: Is Active',
	IS_VALID BOOLEAN COMMENT 'BE is_valid: Is Valid',
	USAGE_TYP VARCHAR(255) COMMENT 'BE usage_typ: Usage Type; lookup code from rdm.value.be.ent_hhs_email_usage_type',
	ETL_LOAD_DTM TIMESTAMP_TZ(0) DEFAULT CAST(CONVERT_TIMEZONE('America/Chicago', CAST(CURRENT_TIMESTAMP() AS TIMESTAMP_TZ(9))) AS TIMESTAMP_TZ(0)) COMMENT 'Not in BE: row load time',
	IGR_ACTION VARCHAR(10) COMMENT 'INSERT|UPDATE|REACTIVATE|DELETE - set by the staging proc; DELETE rows go to FEP delete',
	constraint MDM_IGR_EMAIL_PK primary key (SRC_SYSTEM, SRC_PKEY, ROW_PKEY)
)COMMENT='Email group (email), ingress'
;

DROP TABLE IF EXISTS MEMBER;
create or replace TABLE MEMBER (
	SRC_SYSTEM VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourceSystem internal ID (ttf, eci)',
	SRC_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourcePKey of the source record',
	SRC_LAST_UPDATE_DTM TIMESTAMP_TZ(0) COMMENT 'Not in BE: system sourceLastUpdateDate (trust)',
	FULL_NAME VARCHAR(255) COMMENT 'BE full_name: Full Name; mandatory in BE',
	SRC_FULL_NAME VARCHAR(255) COMMENT 'BE src_full_name: Source Full Name; mandatory in BE',
	FIRST_NAME VARCHAR(100) COMMENT 'BE first_name: First Name',
	MIDDLE_NAME VARCHAR(100) COMMENT 'BE middle_name: Middle Name',
	LAST_NAME VARCHAR(100) COMMENT 'BE last_name: Last Name',
	PREFIX_CD VARCHAR(255) COMMENT 'BE prefix_cd: Prefix; lookup code from rdm.value.be.ent_hhs_prefix',
	BIRTH_DATE DATE COMMENT 'BE birth_date: Birth Date',
	ETHNICITY_CD VARCHAR(255) COMMENT 'BE ethnicity_cd: Ethnicity; lookup code from rdm.value.be.ent_hhs_ethnicity',
	SUFFIX_CD VARCHAR(255) COMMENT 'BE suffix_cd: Suffix; lookup code from rdm.value.be.ent_hhs_suffix',
	GENDER_CD VARCHAR(255) COMMENT 'BE gender_cd: Gender; lookup code from rdm.value.be.ent_hhs_gender',
	DEATH_DATE DATE COMMENT 'BE death_date: Death Date',
	SRC_ETHNICITY VARCHAR(50) COMMENT 'BE src_ethnicity: Source Ethnicity',
	SRC_LAST_UPDATE_DATE DATE COMMENT 'BE src_last_update_date: Source Last Update Date',
	RACE_CD VARCHAR(255) COMMENT 'BE race_cd: Race; lookup code from rdm.value.be.ent_hhs_race',
	BIRTH_WEIGHT_GRAMS NUMBER(8,2) COMMENT 'BE birth_weight_grams: Birth Weight Grams',
	SOURCE_RACE VARCHAR(50) COMMENT 'BE source_race: Source Race',
	PREFERRED_LANG VARCHAR(50) COMMENT 'BE preferred_lang: Preferred Language',
	SRC_PREFERRED_LANG VARCHAR(50) COMMENT 'BE src_preferred_lang: Source Preferred Language',
	Y_ONE_DTM TIMESTAMP_TZ(0) COMMENT 'BE y_one_dtm: y_one_dtm',
	Y_ONE_TXT VARCHAR(255) COMMENT 'BE y_one_txt: y_one_txt',
	IGR_READY_STATUS VARCHAR(50) COMMENT 'BE igr_ready_status: Ingress Ready Status',
	ETL_LOAD_DTM TIMESTAMP_TZ(0) DEFAULT CAST(CONVERT_TIMEZONE('America/Chicago', CAST(CURRENT_TIMESTAMP() AS TIMESTAMP_TZ(9))) AS TIMESTAMP_TZ(0)) COMMENT 'Not in BE: row load time',
	IGR_ACTION VARCHAR(10) COMMENT 'INSERT|UPDATE|REACTIVATE|DELETE - set by the staging proc; DELETE rows go to FEP delete',
	constraint MDM_IGR_MEMBER_PK primary key (SRC_SYSTEM, SRC_PKEY)
)COMMENT='Member root, ingress'
;

DROP TABLE IF EXISTS PDQ_ALTERNATE_ID;
create or replace TABLE PDQ_ALTERNATE_ID (
	SRC_SYSTEM VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourceSystem internal ID (ttf, eci)',
	SRC_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourcePKey of the source record',
	ROW_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: source primary key of the Alternate Id row',
	SRC_LAST_UPDATE_DTM TIMESTAMP_TZ(0) COMMENT 'Not in BE: system sourceLastUpdateDate of the row',
	ALT_ID_TYP VARCHAR(255) COMMENT 'BE alt_id_typ: Alt id Type; lookup code from rdm.value.be.ent_hhs_member_alt_id_type; mandatory in BE',
	ALT_ID_VALUE VARCHAR(100) COMMENT 'BE alt_id_value: Alt id Value; mandatory in BE',
	ISSUING_AUTHORITY_NM VARCHAR(255) COMMENT 'BE issuing_authority_nm: Issuing Authority; lookup code from rdm.value.be.ent_hhs_member_alt_id_issue_authority',
	ISSUE_STATUS_CODE VARCHAR(50) COMMENT 'BE issue_status_code: Issue Status Code',
	CV_IND NUMBER(19,0) COMMENT 'BE cv_ind: CV Ind',
	ETL_LOAD_DTM TIMESTAMP_TZ(0) DEFAULT CAST(CONVERT_TIMEZONE('America/Chicago', CAST(CURRENT_TIMESTAMP() AS TIMESTAMP_TZ(9))) AS TIMESTAMP_TZ(0)) COMMENT 'Not in BE: row load time',
	IGR_ACTION VARCHAR(10) COMMENT 'INSERT|UPDATE|REACTIVATE|DELETE - set by the staging proc; DELETE rows go to FEP delete',
	constraint MDM_IGR_PDQ_ALTERNATE_ID_PK primary key (SRC_SYSTEM, SRC_PKEY, ROW_PKEY)
)COMMENT='Pre Data Quality copy of ALTERNATE_ID: Alternate Id group (alternate_id), ingress'
;

DROP TABLE IF EXISTS PDQ_ALTERNATE_NAME;
create or replace TABLE PDQ_ALTERNATE_NAME (
	SRC_SYSTEM VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourceSystem internal ID (ttf, eci)',
	SRC_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourcePKey of the source record',
	ROW_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: source primary key of the Alternate name row',
	SRC_LAST_UPDATE_DTM TIMESTAMP_TZ(0) COMMENT 'Not in BE: system sourceLastUpdateDate of the row',
	ALTERNATE_NAME VARCHAR(255) COMMENT 'BE alternate_name: Alternate name',
	ETL_LOAD_DTM TIMESTAMP_TZ(0) DEFAULT CAST(CONVERT_TIMEZONE('America/Chicago', CAST(CURRENT_TIMESTAMP() AS TIMESTAMP_TZ(9))) AS TIMESTAMP_TZ(0)) COMMENT 'Not in BE: row load time',
	IGR_ACTION VARCHAR(10) COMMENT 'INSERT|UPDATE|REACTIVATE|DELETE - set by the staging proc; DELETE rows go to FEP delete',
	constraint MDM_IGR_PDQ_ALTERNATE_NAME_PK primary key (SRC_SYSTEM, SRC_PKEY, ROW_PKEY)
)COMMENT='Pre Data Quality copy of ALTERNATE_NAME: Alternate name group (alternate_name), ingress'
;

DROP TABLE IF EXISTS PDQ_EMAIL;
create or replace TABLE PDQ_EMAIL (
	SRC_SYSTEM VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourceSystem internal ID (ttf, eci)',
	SRC_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourcePKey of the source record',
	ROW_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: source primary key of the Email row',
	SRC_LAST_UPDATE_DTM TIMESTAMP_TZ(0) COMMENT 'Not in BE: system sourceLastUpdateDate of the row',
	EMAIL VARCHAR(100) COMMENT 'BE email: Email Address; mandatory in BE',
	IS_ACTIVE BOOLEAN COMMENT 'BE is_active: Is Active',
	IS_VALID BOOLEAN COMMENT 'BE is_valid: Is Valid',
	USAGE_TYP VARCHAR(255) COMMENT 'BE usage_typ: Usage Type; lookup code from rdm.value.be.ent_hhs_email_usage_type',
	ETL_LOAD_DTM TIMESTAMP_TZ(0) DEFAULT CAST(CONVERT_TIMEZONE('America/Chicago', CAST(CURRENT_TIMESTAMP() AS TIMESTAMP_TZ(9))) AS TIMESTAMP_TZ(0)) COMMENT 'Not in BE: row load time',
	IGR_ACTION VARCHAR(10) COMMENT 'INSERT|UPDATE|REACTIVATE|DELETE - set by the staging proc; DELETE rows go to FEP delete',
	constraint MDM_IGR_PDQ_EMAIL_PK primary key (SRC_SYSTEM, SRC_PKEY, ROW_PKEY)
)COMMENT='Pre Data Quality copy of EMAIL: Email group (email), ingress'
;

DROP TABLE IF EXISTS PDQ_MEMBER;
create or replace TABLE PDQ_MEMBER (
	SRC_SYSTEM VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourceSystem internal ID (ttf, eci)',
	SRC_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourcePKey of the source record',
	SRC_LAST_UPDATE_DTM TIMESTAMP_TZ(0) COMMENT 'Not in BE: system sourceLastUpdateDate (trust)',
	FULL_NAME VARCHAR(255) COMMENT 'BE full_name: Full Name; mandatory in BE',
	SRC_FULL_NAME VARCHAR(255) COMMENT 'BE src_full_name: Source Full Name; mandatory in BE',
	FIRST_NAME VARCHAR(100) COMMENT 'BE first_name: First Name',
	MIDDLE_NAME VARCHAR(100) COMMENT 'BE middle_name: Middle Name',
	LAST_NAME VARCHAR(100) COMMENT 'BE last_name: Last Name',
	PREFIX_CD VARCHAR(255) COMMENT 'BE prefix_cd: Prefix; lookup code from rdm.value.be.ent_hhs_prefix',
	BIRTH_DATE DATE COMMENT 'BE birth_date: Birth Date',
	ETHNICITY_CD VARCHAR(255) COMMENT 'BE ethnicity_cd: Ethnicity; lookup code from rdm.value.be.ent_hhs_ethnicity',
	SUFFIX_CD VARCHAR(255) COMMENT 'BE suffix_cd: Suffix; lookup code from rdm.value.be.ent_hhs_suffix',
	GENDER_CD VARCHAR(255) COMMENT 'BE gender_cd: Gender; lookup code from rdm.value.be.ent_hhs_gender',
	DEATH_DATE DATE COMMENT 'BE death_date: Death Date',
	SRC_ETHNICITY VARCHAR(50) COMMENT 'BE src_ethnicity: Source Ethnicity',
	SRC_LAST_UPDATE_DATE DATE COMMENT 'BE src_last_update_date: Source Last Update Date',
	RACE_CD VARCHAR(255) COMMENT 'BE race_cd: Race; lookup code from rdm.value.be.ent_hhs_race',
	BIRTH_WEIGHT_GRAMS NUMBER(8,2) COMMENT 'BE birth_weight_grams: Birth Weight Grams',
	SOURCE_RACE VARCHAR(50) COMMENT 'BE source_race: Source Race',
	PREFERRED_LANG VARCHAR(50) COMMENT 'BE preferred_lang: Preferred Language',
	SRC_PREFERRED_LANG VARCHAR(50) COMMENT 'BE src_preferred_lang: Source Preferred Language',
	Y_ONE_DTM TIMESTAMP_TZ(0) COMMENT 'BE y_one_dtm: y_one_dtm',
	Y_ONE_TXT VARCHAR(255) COMMENT 'BE y_one_txt: y_one_txt',
	IGR_READY_STATUS VARCHAR(50) COMMENT 'BE igr_ready_status: Ingress Ready Status',
	ETL_LOAD_DTM TIMESTAMP_TZ(0) DEFAULT CAST(CONVERT_TIMEZONE('America/Chicago', CAST(CURRENT_TIMESTAMP() AS TIMESTAMP_TZ(9))) AS TIMESTAMP_TZ(0)) COMMENT 'Not in BE: row load time',
	IGR_ACTION VARCHAR(10) COMMENT 'INSERT|UPDATE|REACTIVATE|DELETE - set by the staging proc; DELETE rows go to FEP delete',
	constraint MDM_IGR_PDQ_MEMBER_PK primary key (SRC_SYSTEM, SRC_PKEY)
)COMMENT='Pre Data Quality copy of MEMBER: Member root, ingress'
;

DROP TABLE IF EXISTS PDQ_PHONE;
create or replace TABLE PDQ_PHONE (
	SRC_SYSTEM VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourceSystem internal ID (ttf, eci)',
	SRC_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourcePKey of the source record',
	ROW_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: source primary key of the Phone row',
	SRC_LAST_UPDATE_DTM TIMESTAMP_TZ(0) COMMENT 'Not in BE: system sourceLastUpdateDate of the row',
	PHONE_NUMBER VARCHAR(50) COMMENT 'BE phone_number: Phone Number; mandatory in BE',
	PHONE_NUMBER_EXTN VARCHAR(10) COMMENT 'BE phone_number_extn: Phone Number Extn',
	PHONE_TYP VARCHAR(255) COMMENT 'BE phone_typ: Phone Type; lookup code from rdm.value.be.ent_hhs_phone_type',
	USAGE_TYP VARCHAR(255) COMMENT 'BE usage_typ: Usage Type; lookup code from rdm.value.be.ent_hhs_phone_usage_type',
	PREFERENCE_LVL VARCHAR(255) COMMENT 'BE preference_lvl: Preference Level; lookup code from rdm.value.be.ent_hhs_phone_preference_lvl',
	ETL_LOAD_DTM TIMESTAMP_TZ(0) DEFAULT CAST(CONVERT_TIMEZONE('America/Chicago', CAST(CURRENT_TIMESTAMP() AS TIMESTAMP_TZ(9))) AS TIMESTAMP_TZ(0)) COMMENT 'Not in BE: row load time',
	IGR_ACTION VARCHAR(10) COMMENT 'INSERT|UPDATE|REACTIVATE|DELETE - set by the staging proc; DELETE rows go to FEP delete',
	constraint MDM_IGR_PDQ_PHONE_PK primary key (SRC_SYSTEM, SRC_PKEY, ROW_PKEY)
)COMMENT='Pre Data Quality copy of PHONE: Phone group (phone), ingress'
;

DROP TABLE IF EXISTS PDQ_X_ADDRESS;
create or replace TABLE PDQ_X_ADDRESS (
	SRC_SYSTEM VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourceSystem internal ID (ttf, eci)',
	SRC_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourcePKey of the source record',
	ROW_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: source primary key of the Address row',
	SRC_LAST_UPDATE_DTM TIMESTAMP_TZ(0) COMMENT 'Not in BE: system sourceLastUpdateDate of the row',
	ADDRESS_TYP VARCHAR(255) COMMENT 'BE address_typ: Address Type; lookup code from rdm.value.be.ent_hhs_address_type',
	USAGE_TYP VARCHAR(255) COMMENT 'BE usage_typ: Usage Type; lookup code from rdm.value.be.ent_hhs_address_usage_type',
	PREFERENCE_LVL VARCHAR(255) COMMENT 'BE preference_lvl: Preference Level; lookup code from rdm.value.be.ent_hhs_address_perference_level',
	ADDRESS_LINE_1 VARCHAR(255) COMMENT 'BE address_line_1: Address Line 1',
	ADDRESS_LINE_2 VARCHAR(255) COMMENT 'BE address_line_2: Address Line 2',
	ADDRESS_LINE_3 VARCHAR(100) COMMENT 'BE address_line_3: Address Line 3',
	ADDRESS_LINE_4 VARCHAR(100) COMMENT 'BE address_line_4: Address Line 4',
	BUILDING_NAME_NUMBER VARCHAR(255) COMMENT 'BE building_name_number: Building Name and Number',
	FLOOR_NUMBER VARCHAR(255) COMMENT 'BE floor_number: Floor Number',
	CITY VARCHAR(255) COMMENT 'BE city: City',
	COUNTY_NM VARCHAR(255) COMMENT 'BE county_nm: County; lookup code from rdm.value.be.ent_hhs_address_county',
	STATE_CD VARCHAR(255) COMMENT 'BE state_cd: State; lookup code from rdm.value.be._ent_state',
	COUNTRY_CD VARCHAR(255) COMMENT 'BE country_cd: Country; lookup code from rdm.value.be._ent_country',
	POSTAL_CODE NUMBER(19,0) COMMENT 'BE postal_code: Postal Code',
	POSTAL_CODE_EXTENSION NUMBER(19,0) COMMENT 'BE postal_code_extension: Postal Code Extension',
	LATTITUDE NUMBER(19,0) COMMENT 'BE lattitude: Lattitude',
	LONGITUDE NUMBER(19,0) COMMENT 'BE longitude: Longitude',
	VALIDATION_MESSAGE_CODE VARCHAR(10) COMMENT 'BE validation_message_code: Validation Message Code',
	MAILABILITY_SCORE NUMBER(19,0) COMMENT 'BE mailability_score: Mailability Score',
	AD_ADDRESS_TYPE VARCHAR(10) COMMENT 'BE ad_address_type: AD Address Type',
	ORG_NAME VARCHAR(255) COMMENT 'BE org_name: Org Name',
	BUILDING_NUMBER VARCHAR(50) COMMENT 'BE building_number: Building Number',
	EFFECTIVE_START_DATE DATE COMMENT 'BE effective_start_date: Effective Start Date',
	EFFECTIVE_END_DATE DATE COMMENT 'BE effective_end_date: Effective End Date',
	ETL_LOAD_DTM TIMESTAMP_TZ(0) DEFAULT CAST(CONVERT_TIMEZONE('America/Chicago', CAST(CURRENT_TIMESTAMP() AS TIMESTAMP_TZ(9))) AS TIMESTAMP_TZ(0)) COMMENT 'Not in BE: row load time',
	IGR_ACTION VARCHAR(10) COMMENT 'INSERT|UPDATE|REACTIVATE|DELETE - set by the staging proc; DELETE rows go to FEP delete',
	constraint MDM_IGR_PDQ_X_ADDRESS_PK primary key (SRC_SYSTEM, SRC_PKEY, ROW_PKEY)
)COMMENT='Pre Data Quality copy of X_ADDRESS: Address group (x_address), ingress'
;

DROP TABLE IF EXISTS PHONE;
create or replace TABLE PHONE (
	SRC_SYSTEM VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourceSystem internal ID (ttf, eci)',
	SRC_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourcePKey of the source record',
	ROW_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: source primary key of the Phone row',
	SRC_LAST_UPDATE_DTM TIMESTAMP_TZ(0) COMMENT 'Not in BE: system sourceLastUpdateDate of the row',
	PHONE_NUMBER VARCHAR(50) COMMENT 'BE phone_number: Phone Number; mandatory in BE',
	PHONE_NUMBER_EXTN VARCHAR(10) COMMENT 'BE phone_number_extn: Phone Number Extn',
	PHONE_TYP VARCHAR(255) COMMENT 'BE phone_typ: Phone Type; lookup code from rdm.value.be.ent_hhs_phone_type',
	USAGE_TYP VARCHAR(255) COMMENT 'BE usage_typ: Usage Type; lookup code from rdm.value.be.ent_hhs_phone_usage_type',
	PREFERENCE_LVL VARCHAR(255) COMMENT 'BE preference_lvl: Preference Level; lookup code from rdm.value.be.ent_hhs_phone_preference_lvl',
	ETL_LOAD_DTM TIMESTAMP_TZ(0) DEFAULT CAST(CONVERT_TIMEZONE('America/Chicago', CAST(CURRENT_TIMESTAMP() AS TIMESTAMP_TZ(9))) AS TIMESTAMP_TZ(0)) COMMENT 'Not in BE: row load time',
	IGR_ACTION VARCHAR(10) COMMENT 'INSERT|UPDATE|REACTIVATE|DELETE - set by the staging proc; DELETE rows go to FEP delete',
	constraint MDM_IGR_PHONE_PK primary key (SRC_SYSTEM, SRC_PKEY, ROW_PKEY)
)COMMENT='Phone group (phone), ingress'
;

DROP TABLE IF EXISTS X_ADDRESS;
create or replace TABLE X_ADDRESS (
	SRC_SYSTEM VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourceSystem internal ID (ttf, eci)',
	SRC_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: B360 sourcePKey of the source record',
	ROW_PKEY VARCHAR(255) NOT NULL COMMENT 'Not in BE: source primary key of the Address row',
	SRC_LAST_UPDATE_DTM TIMESTAMP_TZ(0) COMMENT 'Not in BE: system sourceLastUpdateDate of the row',
	ADDRESS_TYP VARCHAR(255) COMMENT 'BE address_typ: Address Type; lookup code from rdm.value.be.ent_hhs_address_type',
	USAGE_TYP VARCHAR(255) COMMENT 'BE usage_typ: Usage Type; lookup code from rdm.value.be.ent_hhs_address_usage_type',
	PREFERENCE_LVL VARCHAR(255) COMMENT 'BE preference_lvl: Preference Level; lookup code from rdm.value.be.ent_hhs_address_perference_level',
	ADDRESS_LINE_1 VARCHAR(255) COMMENT 'BE address_line_1: Address Line 1',
	ADDRESS_LINE_2 VARCHAR(255) COMMENT 'BE address_line_2: Address Line 2',
	ADDRESS_LINE_3 VARCHAR(100) COMMENT 'BE address_line_3: Address Line 3',
	ADDRESS_LINE_4 VARCHAR(100) COMMENT 'BE address_line_4: Address Line 4',
	BUILDING_NAME_NUMBER VARCHAR(255) COMMENT 'BE building_name_number: Building Name and Number',
	FLOOR_NUMBER VARCHAR(255) COMMENT 'BE floor_number: Floor Number',
	CITY VARCHAR(255) COMMENT 'BE city: City',
	COUNTY_NM VARCHAR(255) COMMENT 'BE county_nm: County; lookup code from rdm.value.be.ent_hhs_address_county',
	STATE_CD VARCHAR(255) COMMENT 'BE state_cd: State; lookup code from rdm.value.be._ent_state',
	COUNTRY_CD VARCHAR(255) COMMENT 'BE country_cd: Country; lookup code from rdm.value.be._ent_country',
	POSTAL_CODE NUMBER(19,0) COMMENT 'BE postal_code: Postal Code',
	POSTAL_CODE_EXTENSION NUMBER(19,0) COMMENT 'BE postal_code_extension: Postal Code Extension',
	LATTITUDE NUMBER(19,0) COMMENT 'BE lattitude: Lattitude',
	LONGITUDE NUMBER(19,0) COMMENT 'BE longitude: Longitude',
	VALIDATION_MESSAGE_CODE VARCHAR(10) COMMENT 'BE validation_message_code: Validation Message Code',
	MAILABILITY_SCORE NUMBER(19,0) COMMENT 'BE mailability_score: Mailability Score',
	AD_ADDRESS_TYPE VARCHAR(10) COMMENT 'BE ad_address_type: AD Address Type',
	ORG_NAME VARCHAR(255) COMMENT 'BE org_name: Org Name',
	BUILDING_NUMBER VARCHAR(50) COMMENT 'BE building_number: Building Number',
	EFFECTIVE_START_DATE DATE COMMENT 'BE effective_start_date: Effective Start Date',
	EFFECTIVE_END_DATE DATE COMMENT 'BE effective_end_date: Effective End Date',
	ETL_LOAD_DTM TIMESTAMP_TZ(0) DEFAULT CAST(CONVERT_TIMEZONE('America/Chicago', CAST(CURRENT_TIMESTAMP() AS TIMESTAMP_TZ(9))) AS TIMESTAMP_TZ(0)) COMMENT 'Not in BE: row load time',
	IGR_ACTION VARCHAR(10) COMMENT 'INSERT|UPDATE|REACTIVATE|DELETE - set by the staging proc; DELETE rows go to FEP delete',
	constraint MDM_IGR_X_ADDRESS_PK primary key (SRC_SYSTEM, SRC_PKEY, ROW_PKEY)
)COMMENT='Address group (x_address), ingress'
;

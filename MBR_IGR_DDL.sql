-- Member business entity (member) - one-to-one Snowflake DDL
-- Source org: PMAS_IDMC_DEV. Prefix MBR: MBR_IGR_* = ingress (source landing),
-- MBR_EGR_* = egress (master). CREATE only: no DROP, no TRUNCATE.
-- Lookups: ingress carries the Code; egress carries the Code plus <FIELD>_NAME.
-- Applied Dec 30
-- ===== INGRESS =====
-- Member root, ingress

DROP TABLE IF EXISTS MBR_IGR_MEMBER;

CREATE TABLE IF NOT EXISTS MBR_IGR_MEMBER (
    SRC_SYSTEM            VARCHAR(255) NOT NULL COMMENT 'B360 sourceSystem (internal ID)',
    SRC_PKEY              VARCHAR(255) NOT NULL COMMENT 'B360 sourcePKey of the source record',
    SRC_LAST_UPDATE_DTM   TIMESTAMP_TZ(0) COMMENT 'System _cm.sourceLastUpdateDate (trust)',
    FULL_NAME             VARCHAR(255) COMMENT 'Full Name; mandatory in BE',
    SRC_FULL_NAME         VARCHAR(255) COMMENT 'Source Full Name; mandatory in BE',
    FIRST_NAME            VARCHAR(100) COMMENT 'First Name',
    MIDDLE_NAME           VARCHAR(100) COMMENT 'Middle Name',
    LAST_NAME             VARCHAR(100) COMMENT 'Last Name',
    PREFIX_CD             VARCHAR(255) COMMENT 'Prefix; lookup code from rdm.value.be.ent_hhs_prefix',
    -- SUFFIX                VARCHAR(255) COMMENT 'dis_Suffix; lookup code from rdm.value.be.ent_hhs_suffix; disabled in BE',
    -- GENDER                VARCHAR(255) COMMENT 'dis_Gender; lookup code from rdm.value.be.ent_hhs_gender; disabled in BE',
    BIRTH_DATE            DATE COMMENT 'Birth Date',
    ETHNICITY_CD          VARCHAR(255) COMMENT 'Ethnicity; lookup code from rdm.value.be.ent_hhs_ethnicity',
    SUFFIX_CD             VARCHAR(255) COMMENT 'Suffix; lookup code from rdm.value.be.ent_hhs_suffix',
    GENDER_CD             VARCHAR(255) COMMENT 'Gender; lookup code from rdm.value.be.ent_hhs_gender',
    DEATH_DATE            DATE COMMENT 'Death Date',
    SRC_ETHNICITY         VARCHAR(50) COMMENT 'Source Ethnicity',
    SRC_LAST_UPDATE_DATE  DATE COMMENT 'Source Last Update Date',
    RACE_CD               VARCHAR(255) COMMENT 'Race; lookup code from rdm.value.be.ent_hhs_race',
    BIRTH_WEIGHT_GRAMS    NUMBER(8,2) COMMENT 'Birth Weight Grams',
    SOURCE_RACE           VARCHAR(50) COMMENT 'Source Race',
    PREFERRED_LANG        VARCHAR(50) COMMENT 'Preferred Language',
    SRC_PREFERRED_LANG    VARCHAR(50) COMMENT 'Source Preferred Language',
    Y_ONE_DTM             TIMESTAMP_TZ(0) COMMENT 'y_one_dtm',
    Y_ONE_TXT             VARCHAR(255) COMMENT 'y_one_txt',
    IGR_READY_STATUS      VARCHAR(50) COMMENT 'Ingress Ready Status',
    ETL_LOAD_DTM          TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0) COMMENT 'Not in BE: row load time',
    CONSTRAINT MBR_IGR_MEMBER_PK PRIMARY KEY (SRC_SYSTEM, SRC_PKEY)
) COMMENT='Member root, ingress';



DROP TABLE IF EXISTS MBR_IGR_PDQ_MEMBER;
CREATE TABLE IF NOT EXISTS MBR_IGR_PDQ_MEMBER (
    SRC_SYSTEM            VARCHAR(255) NOT NULL COMMENT 'B360 sourceSystem (internal ID)',
    SRC_PKEY              VARCHAR(255) NOT NULL COMMENT 'B360 sourcePKey of the source record',
    SRC_LAST_UPDATE_DTM   TIMESTAMP_TZ(0) COMMENT 'System _cm.sourceLastUpdateDate (trust)',
    FULL_NAME             VARCHAR(255) COMMENT 'Full Name; mandatory in BE',
    SRC_FULL_NAME         VARCHAR(255) COMMENT 'Source Full Name; mandatory in BE',
    FIRST_NAME            VARCHAR(100) COMMENT 'First Name',
    MIDDLE_NAME           VARCHAR(100) COMMENT 'Middle Name',
    LAST_NAME             VARCHAR(100) COMMENT 'Last Name',
    PREFIX_CD             VARCHAR(255) COMMENT 'Prefix; lookup code from rdm.value.be.ent_hhs_prefix',
    -- SUFFIX                VARCHAR(255) COMMENT 'dis_Suffix; lookup code from rdm.value.be.ent_hhs_suffix; disabled in BE',
    -- GENDER                VARCHAR(255) COMMENT 'dis_Gender; lookup code from rdm.value.be.ent_hhs_gender; disabled in BE',
    BIRTH_DATE            DATE COMMENT 'Birth Date',
    ETHNICITY_CD          VARCHAR(255) COMMENT 'Ethnicity; lookup code from rdm.value.be.ent_hhs_ethnicity',
    SUFFIX_CD             VARCHAR(255) COMMENT 'Suffix; lookup code from rdm.value.be.ent_hhs_suffix',
    GENDER_CD             VARCHAR(255) COMMENT 'Gender; lookup code from rdm.value.be.ent_hhs_gender',
    DEATH_DATE            DATE COMMENT 'Death Date',
    SRC_ETHNICITY         VARCHAR(50) COMMENT 'Source Ethnicity',
    SRC_LAST_UPDATE_DATE  DATE COMMENT 'Source Last Update Date',
    RACE_CD               VARCHAR(255) COMMENT 'Race; lookup code from rdm.value.be.ent_hhs_race',
    BIRTH_WEIGHT_GRAMS    NUMBER(8,2) COMMENT 'Birth Weight Grams',
    SOURCE_RACE           VARCHAR(50) COMMENT 'Source Race',
    PREFERRED_LANG        VARCHAR(50) COMMENT 'Preferred Language',
    SRC_PREFERRED_LANG    VARCHAR(50) COMMENT 'Source Preferred Language',
    Y_ONE_DTM             TIMESTAMP_TZ(0) COMMENT 'y_one_dtm',
    Y_ONE_TXT             VARCHAR(255) COMMENT 'y_one_txt',
    IGR_READY_STATUS      VARCHAR(50) COMMENT 'Ingress Ready Status',
    ETL_LOAD_DTM          TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0) COMMENT 'Not in BE: row load time',
    CONSTRAINT MBR_IGR_MEMBER_PK PRIMARY KEY (SRC_SYSTEM, SRC_PKEY)
) COMMENT = 'Pre Data Quality - Member root, ingress';




-- Address group, ingress
DROP TABLE IF EXISTS MBR_IGR_X_ADDRESS;

CREATE TABLE IF NOT EXISTS MBR_IGR_X_ADDRESS (
    SRC_SYSTEM               VARCHAR(255) NOT NULL COMMENT 'B360 sourceSystem (internal ID)',
    SRC_PKEY                 VARCHAR(255) NOT NULL COMMENT 'B360 sourcePKey of the source record',
    ROW_PKEY                 VARCHAR(255) NOT NULL COMMENT 'Source primary key of the Address row',
    SRC_LAST_UPDATE_DTM      TIMESTAMP_TZ(0) COMMENT 'System _cm.sourceLastUpdateDate of the row',
    ADDRESS_TYP              VARCHAR(255) COMMENT 'Address Type; lookup code from rdm.value.be.ent_hhs_address_type',
    USAGE_TYP                VARCHAR(255) COMMENT 'Usage Type; lookup code from rdm.value.be.ent_hhs_address_usage_type',
    PREFERENCE_LVL           VARCHAR(255) COMMENT 'Preference Level; lookup code from rdm.value.be.ent_hhs_address_perference_level',
    ADDRESS_LINE_1           VARCHAR(255) COMMENT 'Address Line 1',
    ADDRESS_LINE_2           VARCHAR(255) COMMENT 'Address Line 2',
    ADDRESS_LINE_3           VARCHAR(100) COMMENT 'Address Line 3',
    ADDRESS_LINE_4           VARCHAR(100) COMMENT 'Address Line 4',
    BUILDING_NAME_NUMBER     VARCHAR(255) COMMENT 'Building Name and Number',
    FLOOR_NUMBER             VARCHAR(255) COMMENT 'Floor Number',
    CITY                     VARCHAR(255) COMMENT 'City',
    COUNTY_NM                VARCHAR(255) COMMENT 'County; lookup code from rdm.value.be.ent_hhs_address_county',
    STATE_CD                 VARCHAR(255) COMMENT 'State; lookup code from rdm.value.be._ent_state',
    COUNTRY_CD               VARCHAR(255) COMMENT 'Country; lookup code from rdm.value.be._ent_country',
    POSTAL_CODE              NUMBER(19,0) COMMENT 'Postal Code',
    POSTAL_CODE_EXTENSION    NUMBER(19,0) COMMENT 'Postal Code Extension',
    LATTITUDE                NUMBER(19,0) COMMENT 'Lattitude',
    LONGITUDE                NUMBER(19,0) COMMENT 'Longitude',
    VALIDATION_MESSAGE_CODE  VARCHAR(10) COMMENT 'Validation Message Code',
    MAILABILITY_SCORE        NUMBER(19,0) COMMENT 'Mailability Score',
    AD_ADDRESS_TYPE          VARCHAR(10) COMMENT 'AD Address Type',
    ORG_NAME                 VARCHAR(255) COMMENT 'Org Name',
    BUILDING_NUMBER          VARCHAR(50) COMMENT 'Building Number',
    EFFECTIVE_START_DATE     DATE COMMENT 'Effective Start Date',
    EFFECTIVE_END_DATE       DATE COMMENT 'Effective End Date',
    ETL_LOAD_DTM             TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0) COMMENT 'Not in BE: row load time',
    CONSTRAINT MBR_IGR_X_ADDRESS_PK PRIMARY KEY (SRC_SYSTEM, SRC_PKEY, ROW_PKEY)
)
COMMENT = 'Address group, ingress';


DROP TABLE IF EXISTS MBR_IGR_PDQ_X_ADDRESS;

CREATE TABLE IF NOT EXISTS MBR_IGR_PDQ_X_ADDRESS (
    SRC_SYSTEM               VARCHAR(255) NOT NULL COMMENT 'B360 sourceSystem (internal ID)',
    SRC_PKEY                 VARCHAR(255) NOT NULL COMMENT 'B360 sourcePKey of the source record',
    ROW_PKEY                 VARCHAR(255) NOT NULL COMMENT 'Source primary key of the Address row',
    SRC_LAST_UPDATE_DTM      TIMESTAMP_TZ(0) COMMENT 'System _cm.sourceLastUpdateDate of the row',
    ADDRESS_TYP              VARCHAR(255) COMMENT 'Address Type; lookup code from rdm.value.be.ent_hhs_address_type',
    USAGE_TYP                VARCHAR(255) COMMENT 'Usage Type; lookup code from rdm.value.be.ent_hhs_address_usage_type',
    PREFERENCE_LVL           VARCHAR(255) COMMENT 'Preference Level; lookup code from rdm.value.be.ent_hhs_address_perference_level',
    ADDRESS_LINE_1           VARCHAR(255) COMMENT 'Address Line 1',
    ADDRESS_LINE_2           VARCHAR(255) COMMENT 'Address Line 2',
    ADDRESS_LINE_3           VARCHAR(100) COMMENT 'Address Line 3',
    ADDRESS_LINE_4           VARCHAR(100) COMMENT 'Address Line 4',
    BUILDING_NAME_NUMBER     VARCHAR(255) COMMENT 'Building Name and Number',
    FLOOR_NUMBER             VARCHAR(255) COMMENT 'Floor Number',
    CITY                     VARCHAR(255) COMMENT 'City',
    COUNTY_NM                VARCHAR(255) COMMENT 'County; lookup code from rdm.value.be.ent_hhs_address_county',
    STATE_CD                 VARCHAR(255) COMMENT 'State; lookup code from rdm.value.be._ent_state',
    COUNTRY_CD               VARCHAR(255) COMMENT 'Country; lookup code from rdm.value.be._ent_country',
    POSTAL_CODE              NUMBER(19,0) COMMENT 'Postal Code',
    POSTAL_CODE_EXTENSION    NUMBER(19,0) COMMENT 'Postal Code Extension',
    LATTITUDE                NUMBER(19,0) COMMENT 'Lattitude',
    LONGITUDE                NUMBER(19,0) COMMENT 'Longitude',
    VALIDATION_MESSAGE_CODE  VARCHAR(10) COMMENT 'Validation Message Code',
    MAILABILITY_SCORE        NUMBER(19,0) COMMENT 'Mailability Score',
    AD_ADDRESS_TYPE          VARCHAR(10) COMMENT 'AD Address Type',
    ORG_NAME                 VARCHAR(255) COMMENT 'Org Name',
    BUILDING_NUMBER          VARCHAR(50) COMMENT 'Building Number',
    EFFECTIVE_START_DATE     DATE COMMENT 'Effective Start Date',
    EFFECTIVE_END_DATE       DATE COMMENT 'Effective End Date',
    ETL_LOAD_DTM             TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0) COMMENT 'Not in BE: row load time',
    CONSTRAINT MBR_IGR_X_ADDRESS_PK PRIMARY KEY (SRC_SYSTEM, SRC_PKEY, ROW_PKEY)
)
COMMENT = 'PRE Data Quality  Address group, ingress';


-- Alternate Id group, ingress

DROP TABLE IF EXISTS MBR_IGR_ALTERNATE_ID;


CREATE TABLE IF NOT EXISTS MBR_IGR_ALTERNATE_ID (
    SRC_SYSTEM            VARCHAR(255) NOT NULL COMMENT 'B360 sourceSystem (internal ID)',
    SRC_PKEY              VARCHAR(255) NOT NULL COMMENT 'B360 sourcePKey of the source record',
    ROW_PKEY              VARCHAR(255) NOT NULL COMMENT 'Source primary key of the Alternate Id row',
    SRC_LAST_UPDATE_DTM   TIMESTAMP_TZ(0) COMMENT 'System _cm.sourceLastUpdateDate of the row',
    ALT_ID_TYP            VARCHAR(255) COMMENT 'Alt id Type; lookup code from rdm.value.be.ent_hhs_member_alt_id_type; mandatory in BE',
    ALT_ID_VALUE          VARCHAR(100) COMMENT 'Alt id Value; mandatory in BE',
    ISSUING_AUTHORITY_NM  VARCHAR(255) COMMENT 'Issuing Authority; lookup code from rdm.value.be.ent_hhs_member_alt_id_issue_authority',
    ISSUE_STATUS_CODE     VARCHAR(50) COMMENT 'Issue Status Code',
    CV_IND                NUMBER(19,0) COMMENT 'CV Ind',
    ETL_LOAD_DTM          TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0) COMMENT 'Not in BE: row load time',
    CONSTRAINT MBR_IGR_ALTERNATE_ID_PK PRIMARY KEY (SRC_SYSTEM, SRC_PKEY, ROW_PKEY)
)
COMMENT = 'Alternate Id group, ingress';


DROP TABLE IF EXISTS MBR_IGR_PDQ_ALTERNATE_ID;

CREATE TABLE IF NOT EXISTS MBR_IGR_PDQ_ALTERNATE_ID (
    SRC_SYSTEM            VARCHAR(255) NOT NULL COMMENT 'B360 sourceSystem (internal ID)',
    SRC_PKEY              VARCHAR(255) NOT NULL COMMENT 'B360 sourcePKey of the source record',
    ROW_PKEY              VARCHAR(255) NOT NULL COMMENT 'Source primary key of the Alternate Id row',
    SRC_LAST_UPDATE_DTM   TIMESTAMP_TZ(0) COMMENT 'System _cm.sourceLastUpdateDate of the row',
    ALT_ID_TYP            VARCHAR(255) COMMENT 'Alt id Type; lookup code from rdm.value.be.ent_hhs_member_alt_id_type; mandatory in BE',
    ALT_ID_VALUE          VARCHAR(100) COMMENT 'Alt id Value; mandatory in BE',
    ISSUING_AUTHORITY_NM  VARCHAR(255) COMMENT 'Issuing Authority; lookup code from rdm.value.be.ent_hhs_member_alt_id_issue_authority',
    ISSUE_STATUS_CODE     VARCHAR(50) COMMENT 'Issue Status Code',
    CV_IND                NUMBER(19,0) COMMENT 'CV Ind',
    ETL_LOAD_DTM          TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0) COMMENT 'Not in BE: row load time',
    CONSTRAINT MBR_IGR_ALTERNATE_ID_PK PRIMARY KEY (SRC_SYSTEM, SRC_PKEY, ROW_PKEY)
)
COMMENT = 'Pre Data Quality Alternate Id group, ingress';


-- Email group, ingress

DROP TABLE IF EXISTS MBR_IGR_EMAIL;

CREATE TABLE IF NOT EXISTS MBR_IGR_EMAIL (
    SRC_SYSTEM           VARCHAR(255) NOT NULL COMMENT 'B360 sourceSystem (internal ID)',
    SRC_PKEY             VARCHAR(255) NOT NULL COMMENT 'B360 sourcePKey of the source record',
    ROW_PKEY             VARCHAR(255) NOT NULL COMMENT 'Source primary key of the Email row',
    SRC_LAST_UPDATE_DTM  TIMESTAMP_TZ(0) COMMENT 'System _cm.sourceLastUpdateDate of the row',
    EMAIL                VARCHAR(100) COMMENT 'Email Address; mandatory in BE',
    IS_ACTIVE            BOOLEAN COMMENT 'Is Active',
    IS_VALID             BOOLEAN COMMENT 'Is Valid',
    USAGE_TYP            VARCHAR(255) COMMENT 'Usage Type; lookup code from rdm.value.be.ent_hhs_email_usage_type',
    ETL_LOAD_DTM TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0) COMMENT 'Not in BE: row load time',
    CONSTRAINT MBR_IGR_MEMBER_PK PRIMARY KEY (SRC_SYSTEM, SRC_PKEY)
) COMMENT = 'Email group, ingress';


DROP TABLE IF EXISTS MBR_IGR_PDQ_EMAIL;

CREATE TABLE IF NOT EXISTS MBR_IGR_PDQ_EMAIL (
    SRC_SYSTEM           VARCHAR(255) NOT NULL COMMENT 'B360 sourceSystem (internal ID)',
    SRC_PKEY             VARCHAR(255) NOT NULL COMMENT 'B360 sourcePKey of the source record',
    ROW_PKEY             VARCHAR(255) NOT NULL COMMENT 'Source primary key of the Email row',
    SRC_LAST_UPDATE_DTM  TIMESTAMP_TZ(0) COMMENT 'System _cm.sourceLastUpdateDate of the row',
    EMAIL                VARCHAR(100) COMMENT 'Email Address; mandatory in BE',
    IS_ACTIVE            BOOLEAN COMMENT 'Is Active',
    IS_VALID             BOOLEAN COMMENT 'Is Valid',
    USAGE_TYP            VARCHAR(255) COMMENT 'Usage Type; lookup code from rdm.value.be.ent_hhs_email_usage_type',
    ETL_LOAD_DTM TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0) COMMENT 'Not in BE: row load time',
    CONSTRAINT MBR_IGR_MEMBER_PK PRIMARY KEY (SRC_SYSTEM, SRC_PKEY)
) COMMENT = 'Pre Data Quality Email group, ingress';



-- Phone group, ingress
DROP TABLE IF EXISTS MBR_IGR_PHONE;

CREATE TABLE IF NOT EXISTS MBR_IGR_PHONE (
    SRC_SYSTEM           VARCHAR(255) NOT NULL COMMENT 'B360 sourceSystem (internal ID)',
    SRC_PKEY             VARCHAR(255) NOT NULL COMMENT 'B360 sourcePKey of the source record',
    ROW_PKEY             VARCHAR(255) NOT NULL COMMENT 'Source primary key of the Phone row',
    SRC_LAST_UPDATE_DTM  TIMESTAMP_TZ(0) COMMENT 'System _cm.sourceLastUpdateDate of the row',
    PHONE_NUMBER         VARCHAR(50) COMMENT 'Phone Number; mandatory in BE',
    PHONE_NUMBER_EXTN    VARCHAR(10) COMMENT 'Phone Number Extn',
    PHONE_TYP            VARCHAR(255) COMMENT 'Phone Type; lookup code from rdm.value.be.ent_hhs_phone_type',
    USAGE_TYP            VARCHAR(255) COMMENT 'Usage Type; lookup code from rdm.value.be.ent_hhs_phone_usage_type',
    PREFERENCE_LVL       VARCHAR(255) COMMENT 'Preference Level; lookup code from rdm.value.be.ent_hhs_phone_preference_lvl',
    ETL_LOAD_DTM TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0) COMMENT 'Not in BE: row load time',
    CONSTRAINT MBR_IGR_MEMBER_PK PRIMARY KEY (SRC_SYSTEM, SRC_PKEY)
)
COMMENT = 'Phone group, ingress';


DROP TABLE IF EXISTS MBR_IGR_PDQ_PHONE;

CREATE TABLE IF NOT EXISTS MBR_IGR_PDQ_PHONE (
    SRC_SYSTEM           VARCHAR(255) NOT NULL COMMENT 'B360 sourceSystem (internal ID)',
    SRC_PKEY             VARCHAR(255) NOT NULL COMMENT 'B360 sourcePKey of the source record',
    ROW_PKEY             VARCHAR(255) NOT NULL COMMENT 'Source primary key of the Phone row',
    SRC_LAST_UPDATE_DTM  TIMESTAMP_TZ(0) COMMENT 'System _cm.sourceLastUpdateDate of the row',
    PHONE_NUMBER         VARCHAR(50) COMMENT 'Phone Number; mandatory in BE',
    PHONE_NUMBER_EXTN    VARCHAR(10) COMMENT 'Phone Number Extn',
    PHONE_TYP            VARCHAR(255) COMMENT 'Phone Type; lookup code from rdm.value.be.ent_hhs_phone_type',
    USAGE_TYP            VARCHAR(255) COMMENT 'Usage Type; lookup code from rdm.value.be.ent_hhs_phone_usage_type',
    PREFERENCE_LVL       VARCHAR(255) COMMENT 'Preference Level; lookup code from rdm.value.be.ent_hhs_phone_preference_lvl',
    ETL_LOAD_DTM TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0) COMMENT 'Not in BE: row load time',
    CONSTRAINT MBR_IGR_MEMBER_PK PRIMARY KEY (SRC_SYSTEM, SRC_PKEY)
) COMMENT = 'Pre Data Quality Phone group, ingress';


-- Alternate name group, ingress
DROP TABLE IF EXISTS MBR_IGR_ALTERNATE_NAME;

CREATE TABLE IF NOT EXISTS MBR_IGR_ALTERNATE_NAME (
    SRC_SYSTEM           VARCHAR(255) NOT NULL COMMENT 'B360 sourceSystem (internal ID)',
    SRC_PKEY             VARCHAR(255) NOT NULL COMMENT 'B360 sourcePKey of the source record',
    ROW_PKEY             VARCHAR(255) NOT NULL COMMENT 'Source primary key of the Alternate name row',
    SRC_LAST_UPDATE_DTM  TIMESTAMP_TZ(0) COMMENT 'System _cm.sourceLastUpdateDate of the row',
    ALTERNATE_NAME       VARCHAR(255) COMMENT 'Alternate name',
    ETL_LOAD_DTM TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0) COMMENT 'Not in BE: row load time',
    CONSTRAINT MBR_IGR_MEMBER_PK PRIMARY KEY (SRC_SYSTEM, SRC_PKEY)
) COMMENT = 'Alternate name group, ingress';


DROP TABLE IF EXISTS MBR_IGR_PDQ_ALTERNATE_NAME ;

CREATE TABLE IF NOT EXISTS MBR_IGR_PDQ_ALTERNATE_NAME (
    SRC_SYSTEM           VARCHAR(255) NOT NULL COMMENT 'B360 sourceSystem (internal ID)',
    SRC_PKEY             VARCHAR(255) NOT NULL COMMENT 'B360 sourcePKey of the source record',
    ROW_PKEY             VARCHAR(255) NOT NULL COMMENT 'Source primary key of the Alternate name row',
    SRC_LAST_UPDATE_DTM  TIMESTAMP_TZ(0) COMMENT 'System _cm.sourceLastUpdateDate of the row',
    ALTERNATE_NAME       VARCHAR(255) COMMENT 'Alternate name',
    ETL_LOAD_DTM TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0) COMMENT 'Not in BE: row load time',
    CONSTRAINT MBR_IGR_MEMBER_PK PRIMARY KEY (SRC_SYSTEM, SRC_PKEY)
) COMMENT = 'Pre Data Quality Alternate name group, ingress';


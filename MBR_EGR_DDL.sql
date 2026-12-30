
-- ===== EGRESS =====
-- Member master, egress
CREATE TABLE IF NOT EXISTS MBR_EGR_MEMBER (
    BUSINESS_ID           VARCHAR(255) NOT NULL COMMENT '_meta.businessId of the master record',
    RECORD_STATE          VARCHAR(255) COMMENT '_meta.status',
    VALIDATION_STATE      VARCHAR(255) COMMENT '_meta.states.validation',
    CREATED_BY            VARCHAR(255) COMMENT '_meta.createdBy',
    CREATION_DTM          TIMESTAMP_TZ(0) COMMENT '_meta.creationDate',
    UPDATED_BY            VARCHAR(255) COMMENT '_meta.updatedBy',
    LAST_UPDATE_DTM       TIMESTAMP_TZ(0) COMMENT '_meta.lastUpdateDate',
    NOT_READY_FOR_MATCH   BOOLEAN COMMENT '_meta.notReadyForMatch',
    FULL_NAME             VARCHAR(255) COMMENT 'Full Name; mandatory in BE',
    SRC_FULL_NAME         VARCHAR(255) COMMENT 'Source Full Name; mandatory in BE',
    FIRST_NAME            VARCHAR(100) COMMENT 'First Name',
    MIDDLE_NAME           VARCHAR(100) COMMENT 'Middle Name',
    LAST_NAME             VARCHAR(100) COMMENT 'Last Name',
    PREFIX_CD             VARCHAR(255) COMMENT 'Prefix; lookup code from rdm.value.be.ent_hhs_prefix',
    PREFIX_CD_NAME        VARCHAR(255) COMMENT 'Prefix display Name',
    -- SUFFIX                VARCHAR(255) COMMENT 'dis_Suffix; lookup code from rdm.value.be.ent_hhs_suffix; disabled in BE',
    -- SUFFIX_NAME           VARCHAR(255) COMMENT 'dis_Suffix display Name',
    -- GENDER                VARCHAR(255) COMMENT 'dis_Gender; lookup code from rdm.value.be.ent_hhs_gender; disabled in BE',
    -- GENDER_NAME           VARCHAR(255) COMMENT 'dis_Gender display Name',
    BIRTH_DATE            DATE COMMENT 'Birth Date',
    ETHNICITY_CD          VARCHAR(255) COMMENT 'Ethnicity; lookup code from rdm.value.be.ent_hhs_ethnicity',
    ETHNICITY_CD_NAME     VARCHAR(255) COMMENT 'Ethnicity display Name',
    SUFFIX_CD             VARCHAR(255) COMMENT 'Suffix; lookup code from rdm.value.be.ent_hhs_suffix',
    SUFFIX_CD_NAME        VARCHAR(255) COMMENT 'Suffix display Name',
    GENDER_CD             VARCHAR(255) COMMENT 'Gender; lookup code from rdm.value.be.ent_hhs_gender',
    GENDER_CD_NAME        VARCHAR(255) COMMENT 'Gender display Name',
    DEATH_DATE            DATE COMMENT 'Death Date',
    SRC_ETHNICITY         VARCHAR(50) COMMENT 'Source Ethnicity',
    SRC_LAST_UPDATE_DATE  DATE COMMENT 'Source Last Update Date',
    RACE_CD               VARCHAR(255) COMMENT 'Race; lookup code from rdm.value.be.ent_hhs_race',
    RACE_CD_NAME          VARCHAR(255) COMMENT 'Race display Name',
    BIRTH_WEIGHT_GRAMS    NUMBER(8,2) COMMENT 'Birth Weight Grams',
    SOURCE_RACE           VARCHAR(50) COMMENT 'Source Race',
    PREFERRED_LANG        VARCHAR(50) COMMENT 'Preferred Language',
    SRC_PREFERRED_LANG    VARCHAR(50) COMMENT 'Source Preferred Language',
    Y_ONE_DTM             TIMESTAMP_TZ(0) COMMENT 'y_one_dtm',
    Y_ONE_TXT             VARCHAR(255) COMMENT 'y_one_txt',
    IGR_READY_STATUS      VARCHAR(50) COMMENT 'Ingress Ready Status',
    ETL_LOAD_DTM          TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0) COMMENT 'Not in BE: row load time',
    CONSTRAINT MBR_EGR_MEMBER_PK PRIMARY KEY (BUSINESS_ID)
)
COMMENT = 'Member master, egress';

-- Address group, egress
CREATE TABLE IF NOT EXISTS MBR_EGR_X_ADDRESS (
    BUSINESS_ID              VARCHAR(255) NOT NULL COMMENT '_meta.businessId of the master record',
    ROW_ID                   VARCHAR(255) NOT NULL COMMENT '_id of the Address row',
    ADDRESS_TYP              VARCHAR(255) COMMENT 'Address Type; lookup code from rdm.value.be.ent_hhs_address_type',
    ADDRESS_TYP_NAME         VARCHAR(255) COMMENT 'Address Type display Name',
    USAGE_TYP                VARCHAR(255) COMMENT 'Usage Type; lookup code from rdm.value.be.ent_hhs_address_usage_type',
    USAGE_TYP_NAME           VARCHAR(255) COMMENT 'Usage Type display Name',
    PREFERENCE_LVL           VARCHAR(255) COMMENT 'Preference Level; lookup code from rdm.value.be.ent_hhs_address_perference_level',
    PREFERENCE_LVL_NAME      VARCHAR(255) COMMENT 'Preference Level display Name',
    ADDRESS_LINE_1           VARCHAR(255) COMMENT 'Address Line 1',
    ADDRESS_LINE_2           VARCHAR(255) COMMENT 'Address Line 2',
    ADDRESS_LINE_3           VARCHAR(100) COMMENT 'Address Line 3',
    ADDRESS_LINE_4           VARCHAR(100) COMMENT 'Address Line 4',
    BUILDING_NAME_NUMBER     VARCHAR(255) COMMENT 'Building Name and Number',
    FLOOR_NUMBER             VARCHAR(255) COMMENT 'Floor Number',
    CITY                     VARCHAR(255) COMMENT 'City',
    COUNTY_NM                VARCHAR(255) COMMENT 'County; lookup code from rdm.value.be.ent_hhs_address_county',
    COUNTY_NM_NAME           VARCHAR(255) COMMENT 'County display Name',
    STATE_CD                 VARCHAR(255) COMMENT 'State; lookup code from rdm.value.be._ent_state',
    STATE_CD_NAME            VARCHAR(255) COMMENT 'State display Name',
    COUNTRY_CD               VARCHAR(255) COMMENT 'Country; lookup code from rdm.value.be._ent_country',
    COUNTRY_CD_NAME          VARCHAR(255) COMMENT 'Country display Name',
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
    CONSTRAINT MBR_EGR_X_ADDRESS_PK PRIMARY KEY (BUSINESS_ID, ROW_ID)
)
COMMENT = 'Address group, egress';

-- Alternate Id group, egress
CREATE TABLE IF NOT EXISTS MBR_EGR_ALTERNATE_ID (
    BUSINESS_ID                VARCHAR(255) NOT NULL COMMENT '_meta.businessId of the master record',
    ROW_ID                     VARCHAR(255) NOT NULL COMMENT '_id of the Alternate Id row',
    ALT_ID_TYP                 VARCHAR(255) COMMENT 'Alt id Type; lookup code from rdm.value.be.ent_hhs_member_alt_id_type; mandatory in BE',
    ALT_ID_TYP_NAME            VARCHAR(255) COMMENT 'Alt id Type display Name',
    ALT_ID_VALUE               VARCHAR(100) COMMENT 'Alt id Value; mandatory in BE',
    ISSUING_AUTHORITY_NM       VARCHAR(255) COMMENT 'Issuing Authority; lookup code from rdm.value.be.ent_hhs_member_alt_id_issue_authority',
    ISSUING_AUTHORITY_NM_NAME  VARCHAR(255) COMMENT 'Issuing Authority display Name',
    ISSUE_STATUS_CODE          VARCHAR(50) COMMENT 'Issue Status Code',
    CV_IND                     NUMBER(19,0) COMMENT 'CV Ind',
    ETL_LOAD_DTM               TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0) COMMENT 'Not in BE: row load time',
    CONSTRAINT MBR_EGR_ALTERNATE_ID_PK PRIMARY KEY (BUSINESS_ID, ROW_ID)
)
COMMENT = 'Alternate Id group, egress';

-- Email group, egress
CREATE TABLE IF NOT EXISTS MBR_EGR_EMAIL (
    BUSINESS_ID     VARCHAR(255) NOT NULL COMMENT '_meta.businessId of the master record',
    ROW_ID          VARCHAR(255) NOT NULL COMMENT '_id of the Email row',
    EMAIL           VARCHAR(100) COMMENT 'Email Address; mandatory in BE',
    IS_ACTIVE       BOOLEAN COMMENT 'Is Active',
    IS_VALID        BOOLEAN COMMENT 'Is Valid',
    USAGE_TYP       VARCHAR(255) COMMENT 'Usage Type; lookup code from rdm.value.be.ent_hhs_email_usage_type',
    USAGE_TYP_NAME  VARCHAR(255) COMMENT 'Usage Type display Name',
    ETL_LOAD_DTM    TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0) COMMENT 'Not in BE: row load time',
    CONSTRAINT MBR_EGR_EMAIL_PK PRIMARY KEY (BUSINESS_ID, ROW_ID)
)
COMMENT = 'Email group, egress';

-- Phone group, egress
CREATE TABLE IF NOT EXISTS MBR_EGR_PHONE (
    BUSINESS_ID          VARCHAR(255) NOT NULL COMMENT '_meta.businessId of the master record',
    ROW_ID               VARCHAR(255) NOT NULL COMMENT '_id of the Phone row',
    PHONE_NUMBER         VARCHAR(50) COMMENT 'Phone Number; mandatory in BE',
    PHONE_NUMBER_EXTN    VARCHAR(10) COMMENT 'Phone Number Extn',
    PHONE_TYP            VARCHAR(255) COMMENT 'Phone Type; lookup code from rdm.value.be.ent_hhs_phone_type',
    PHONE_TYP_NAME       VARCHAR(255) COMMENT 'Phone Type display Name',
    USAGE_TYP            VARCHAR(255) COMMENT 'Usage Type; lookup code from rdm.value.be.ent_hhs_phone_usage_type',
    USAGE_TYP_NAME       VARCHAR(255) COMMENT 'Usage Type display Name',
    PREFERENCE_LVL       VARCHAR(255) COMMENT 'Preference Level; lookup code from rdm.value.be.ent_hhs_phone_preference_lvl',
    PREFERENCE_LVL_NAME  VARCHAR(255) COMMENT 'Preference Level display Name',
    ETL_LOAD_DTM         TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0) COMMENT 'Not in BE: row load time',
    CONSTRAINT MBR_EGR_PHONE_PK PRIMARY KEY (BUSINESS_ID, ROW_ID)
)
COMMENT = 'Phone group, egress';

-- Alternate name group, egress
CREATE TABLE IF NOT EXISTS MBR_EGR_ALTERNATE_NAME (
    BUSINESS_ID     VARCHAR(255) NOT NULL COMMENT '_meta.businessId of the master record',
    ROW_ID          VARCHAR(255) NOT NULL COMMENT '_id of the Alternate name row',
    ALTERNATE_NAME  VARCHAR(255) COMMENT 'Alternate name',
    ETL_LOAD_DTM    TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0) COMMENT 'Not in BE: row load time',
    CONSTRAINT MBR_EGR_ALTERNATE_NAME_PK PRIMARY KEY (BUSINESS_ID, ROW_ID)
)
COMMENT = 'Alternate name group, egress';

-- master to source members, egress
CREATE TABLE IF NOT EXISTS MBR_EGR_MEMBER_XREF (
    BUSINESS_ID      VARCHAR(255) NOT NULL COMMENT '_meta.businessId of the master record',
    SRC_SYSTEM       VARCHAR(255) NOT NULL COMMENT '_meta._members.sourceSystem',
    SRC_PKEY         VARCHAR(255) NOT NULL COMMENT '_meta._members.sourcePKey',
    SRC_BUSINESS_ID  VARCHAR(255) COMMENT '_meta._members.businessId',
    ETL_LOAD_DTM     TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0) COMMENT 'Not in BE: row load time',
    CONSTRAINT MBR_EGR_MEMBER_XREF_PK PRIMARY KEY (BUSINESS_ID, SRC_SYSTEM, SRC_PKEY)
)
COMMENT = 'master to source members, egress';


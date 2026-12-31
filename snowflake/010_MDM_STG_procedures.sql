-- Snowflake DDL for the MDM schemas (live export from the mock 2026-12-31, database names removed).
-- Timestamps TIMESTAMP_TZ(0) (whole seconds, America/Chicago defaults); calendar dates DATE.
-- WARNING: every object is DROPPED (DROP ... IF EXISTS) and recreated: existing data and grants are lost.
SET TARGET_DB = 'DPMAS';  -- the only line to change (Muse mock = MDM_MOCK_DEV)
USE DATABASE IDENTIFIER($TARGET_DB);
USE SCHEMA MDM_STG;

DROP PROCEDURE IF EXISTS "SP_STG_MDM_MBR_TTF"();
CREATE OR REPLACE PROCEDURE "SP_STG_MDM_MBR_TTF"()
RETURNS VARCHAR
LANGUAGE SQL
EXECUTE AS CALLER
AS '
DECLARE
    -- America/Chicago time with offset, whole seconds (Vamsi 2026-12-31: TIMESTAMP_TZ(0), no fractions)
    run_ts  TIMESTAMP_TZ(0) DEFAULT CONVERT_TIMEZONE(''America/Chicago'', CURRENT_TIMESTAMP())::TIMESTAMP_TZ(0);
    n_ins   NUMBER DEFAULT 0;
    n_upd   NUMBER DEFAULT 0;
    n_rea   NUMBER DEFAULT 0;
    n_del   NUMBER DEFAULT 0;
    n_aid   NUMBER DEFAULT 0;
    n_phn   NUMBER DEFAULT 0;
    n_src   NUMBER DEFAULT 0;
BEGIN
    -- 1. Staged TTF members: driver DEMOGRAPHICS, latest row per client in the window
    CREATE OR REPLACE TRANSIENT TABLE MDM_STG.WRK_MBR_TTF_SRC AS
    WITH dem AS (
        SELECT FYC.CLIENTID                           AS CLIENTS_ID,
               LPAD(TO_CHAR(FYC.CLIENTID), 10, ''0'')   AS SRC_PKEY,
               NULLIF(TRIM(DEM.FIRSTNAME), '''')        AS FIRST_NAME,
               NULLIF(TRIM(DEM.MIDDLENAME), '''')       AS MIDDLE_NAME,
               NULLIF(TRIM(DEM.LASTNAME), '''')         AS LAST_NAME,
               TO_DATE(DEM.DOB)                       AS BIRTH_DATE,
               DEM.SEXID, DEM.RACEETHNICITYID,
               NULLIF(TRIM(DEM.PHONE), '''')            AS PHONE_RAW,
               GREATEST(COALESCE(TIMESTAMP_TZ_FROM_PARTS(YEAR(S.SUBMITDATE), MONTH(S.SUBMITDATE), DAY(S.SUBMITDATE),
                                                 0, 0, 0, 0, ''America/Chicago''),   -- SUBMITDATE is a DATE: Chicago midnight
                                 ''1900-01-01 00:00:00 -06:00''::TIMESTAMP_TZ(0)),
                        COALESCE(DEM.UPDATEDDATE, ''1900-01-01 00:00:00 -06:00''::TIMESTAMP_TZ(0)),
                        COALESCE(C.UPDATEDDATE, ''1900-01-01 00:00:00 -06:00''::TIMESTAMP_TZ(0))) AS SRC_LUD,
               ROW_NUMBER() OVER (PARTITION BY FYC.CLIENTID
                                  ORDER BY S.REPORTFORDATE DESC, S.SUBMITDATE DESC) AS RN
          FROM MDM_LDG.LDG_TTF_DEMOGRAPHICS DEM
          JOIN MDM_LDG.LDG_TTF_FYCLIENTS   FYC ON FYC.ID = DEM.FYCLIENTID
          LEFT JOIN MDM_LDG.LDG_TTF_CLIENTS C  ON C.ID   = FYC.CLIENTID   -- UPDATEDDATE only, never decides state
          JOIN MDM_LDG.LDG_TTF_SUBMISSIONS S   ON S.ID   = DEM.SUBMISSIONID
         WHERE S.REPORTFORDATE >= ''2026-03-01''::DATE
    )
    SELECT CLIENTS_ID, SRC_PKEY, FIRST_NAME, MIDDLE_NAME, LAST_NAME,
           NULLIF(ARRAY_TO_STRING(ARRAY_CONSTRUCT_COMPACT(FIRST_NAME, MIDDLE_NAME, LAST_NAME), '' ''), '''') AS FULL_NAME,  -- CONCAT_WS returns NULL if any part is NULL; skip missing middle name
           BIRTH_DATE,
           CASE SEXID WHEN 33 THEN ''F'' WHEN 34 THEN ''M'' ELSE ''U'' END  AS GENDER_CD,
           CASE RACEETHNICITYID WHEN 52 THEN ''AI'' WHEN 53 THEN ''AS'' WHEN 54 THEN ''AA''
                                WHEN 56 THEN ''TR'' WHEN 57 THEN ''NH'' WHEN 61 THEN ''WH'' END AS RACE_CD,
           TO_VARCHAR(RACEETHNICITYID)                                 AS SOURCE_RACE,
           IFF(RACEETHNICITYID = 55, ''HS'', NULL)                       AS ETHNICITY_CD,
           IFF(RACEETHNICITYID = 55, ''55'', NULL)                       AS SRC_ETHNICITY,
           -- phone: digits only, 10 digits (leading 1 dropped from 11); else no phone
           CASE WHEN LENGTH(REGEXP_REPLACE(PHONE_RAW, ''[^0-9]'', '''')) = 10
                THEN REGEXP_REPLACE(PHONE_RAW, ''[^0-9]'', '''')
                WHEN LENGTH(REGEXP_REPLACE(PHONE_RAW, ''[^0-9]'', '''')) = 11
                 AND LEFT(REGEXP_REPLACE(PHONE_RAW, ''[^0-9]'', ''''), 1) = ''1''
                THEN SUBSTR(REGEXP_REPLACE(PHONE_RAW, ''[^0-9]'', ''''), 2) END AS PHONE_NUMBER,
           -- TTF stamps are naive Central wall clock: label them America/Chicago, drop fractions
           TIMESTAMP_TZ_FROM_PARTS(YEAR(SRC_LUD), MONTH(SRC_LUD), DAY(SRC_LUD), HOUR(SRC_LUD),
                                   MINUTE(SRC_LUD), SECOND(SRC_LUD), 0, ''America/Chicago'') AS SRC_LUD,
           (UPPER(FIRST_NAME) = ''DECLINED'' OR UPPER(LAST_NAME) = ''DECLINED''
            OR (FIRST_NAME IS NULL AND MIDDLE_NAME IS NULL AND LAST_NAME IS NULL)) AS IS_DEACTIVATED
      FROM dem
     WHERE RN = 1;
    SELECT COUNT(*) INTO :n_src FROM MDM_STG.WRK_MBR_TTF_SRC;

    -- 2. Action per member key
    CREATE OR REPLACE TRANSIENT TABLE MDM_STG.WRK_MBR_TTF_ACTION AS
    WITH e AS (
        SELECT M.SRC_PKEY, M.RECORD_STATE, M.FIRST_NAME, M.MIDDLE_NAME, M.LAST_NAME, M.FULL_NAME,
               M.BIRTH_DATE, M.GENDER_CD, M.RACE_CD, M.SOURCE_RACE, M.ETHNICITY_CD, M.SRC_ETHNICITY,
               A.ROW_PKEY AS E_AID_PKEY, A.ALT_ID_VALUE AS E_AID_VALUE,
               P.ROW_PKEY AS E_PHN_PKEY, P.PHONE_NUMBER AS E_PHONE
          FROM MDM_EGR.SRC_MEMBER M
          LEFT JOIN MDM_EGR.SRC_ALTERNATE_ID A
                 ON A.SRC_SYSTEM = ''ttf'' AND A.BUSINESS_ID = M.SRC_PKEY
                AND A.ROW_PKEY = M.SRC_PKEY || ''|Member|024''
          LEFT JOIN MDM_EGR.SRC_PHONE P
                 ON P.SRC_SYSTEM = ''ttf'' AND P.BUSINESS_ID = M.SRC_PKEY
                AND P.ROW_PKEY = M.SRC_PKEY || ''|Member|Telephone''
                AND COALESCE(P.RECORD_STATE, ''ACTIVE'') <> ''DELETED''  -- RC: a reconciled deleted slot is no phone
         WHERE M.SRC_SYSTEM = ''ttf''
           AND REGEXP_LIKE(M.SRC_PKEY, ''[0-9]{10}'')          -- guard: TTF-shaped keys only
    )
    SELECT s.SRC_PKEY,
           e.E_AID_PKEY, e.E_PHN_PKEY,
           CASE
             WHEN e.SRC_PKEY IS NOT NULL AND e.RECORD_STATE = ''ACTIVE''
                  AND s.IS_DEACTIVATED                                               THEN ''DELETE''
             WHEN NOT s.IS_DEACTIVATED THEN
               CASE
                 WHEN e.SRC_PKEY IS NULL                                            THEN ''INSERT''
                 WHEN e.RECORD_STATE <> ''ACTIVE''                                    THEN ''REACTIVATE''
                 WHEN EQUAL_NULL(s.FIRST_NAME, e.FIRST_NAME)
                  AND EQUAL_NULL(s.MIDDLE_NAME, e.MIDDLE_NAME)
                  AND EQUAL_NULL(s.LAST_NAME, e.LAST_NAME)
                  AND EQUAL_NULL(s.FULL_NAME, e.FULL_NAME)
                  AND (EQUAL_NULL(s.BIRTH_DATE, e.BIRTH_DATE)
                       OR e.BIRTH_DATE = DATEADD(day, -1, s.BIRTH_DATE))      -- egress -1 day defect
                  AND EQUAL_NULL(s.GENDER_CD, e.GENDER_CD)
                  AND EQUAL_NULL(s.RACE_CD, e.RACE_CD)
                  AND EQUAL_NULL(s.SOURCE_RACE, e.SOURCE_RACE)
                  AND EQUAL_NULL(s.ETHNICITY_CD, e.ETHNICITY_CD)
                  AND EQUAL_NULL(s.SRC_ETHNICITY, e.SRC_ETHNICITY)
                  AND e.E_AID_PKEY IS NOT NULL AND EQUAL_NULL(s.SRC_PKEY, e.E_AID_VALUE)
                  AND EQUAL_NULL(s.PHONE_NUMBER, e.E_PHONE)                         THEN NULL
                 ELSE ''UPDATE''
               END
           END AS IGR_ACTION
      FROM MDM_STG.WRK_MBR_TTF_SRC s          -- driver rows only: absent keys get no action
      LEFT JOIN e ON e.SRC_PKEY = s.SRC_PKEY;

    -- 3. Replace this run''s TTF rows in the ingress tables (one transaction)
    BEGIN TRANSACTION;
    DELETE FROM MDM_IGR.MEMBER         WHERE SRC_SYSTEM = ''ttf'';
    DELETE FROM MDM_IGR.ALTERNATE_ID   WHERE SRC_SYSTEM = ''ttf'';
    DELETE FROM MDM_IGR.PHONE          WHERE SRC_SYSTEM = ''ttf'';
    DELETE FROM MDM_IGR.EMAIL          WHERE SRC_SYSTEM = ''ttf'';
    DELETE FROM MDM_IGR.X_ADDRESS      WHERE SRC_SYSTEM = ''ttf'';
    DELETE FROM MDM_IGR.ALTERNATE_NAME WHERE SRC_SYSTEM = ''ttf'';

    -- Root: full payload for upserts, key only for deletes
    INSERT INTO MDM_IGR.MEMBER
        (SRC_SYSTEM, SRC_PKEY, SRC_LAST_UPDATE_DTM, FULL_NAME, SRC_FULL_NAME, FIRST_NAME, MIDDLE_NAME,
         LAST_NAME, BIRTH_DATE, GENDER_CD, RACE_CD, SOURCE_RACE, ETHNICITY_CD, SRC_ETHNICITY,
         SRC_LAST_UPDATE_DATE, ETL_LOAD_DTM, IGR_ACTION)
    SELECT ''ttf'', a.SRC_PKEY,
           IFF(a.IGR_ACTION = ''DELETE'', :run_ts, s.SRC_LUD),
           s.FULL_NAME, s.FULL_NAME, s.FIRST_NAME, s.MIDDLE_NAME, s.LAST_NAME, s.BIRTH_DATE,
           s.GENDER_CD, s.RACE_CD, s.SOURCE_RACE, s.ETHNICITY_CD, s.SRC_ETHNICITY,
           TO_DATE(IFF(a.IGR_ACTION = ''DELETE'', :run_ts, s.SRC_LUD)), :run_ts, a.IGR_ACTION
      FROM MDM_STG.WRK_MBR_TTF_ACTION a
      LEFT JOIN MDM_STG.WRK_MBR_TTF_SRC s ON s.SRC_PKEY = a.SRC_PKEY
     WHERE a.IGR_ACTION IS NOT NULL;

    -- Alternate Id (TTF ID, type 024): one slot per member
    INSERT INTO MDM_IGR.ALTERNATE_ID
        (SRC_SYSTEM, SRC_PKEY, ROW_PKEY, SRC_LAST_UPDATE_DTM, ALT_ID_TYP, ALT_ID_VALUE,
         ISSUE_STATUS_CODE, ETL_LOAD_DTM, IGR_ACTION)
    SELECT ''ttf'', a.SRC_PKEY, a.SRC_PKEY || ''|Member|024'', s.SRC_LUD, ''024'', s.SRC_PKEY,
           ''Issued'', :run_ts, a.IGR_ACTION
      FROM MDM_STG.WRK_MBR_TTF_ACTION a
      JOIN MDM_STG.WRK_MBR_TTF_SRC s ON s.SRC_PKEY = a.SRC_PKEY
     WHERE a.IGR_ACTION IN (''INSERT'', ''UPDATE'', ''REACTIVATE'');

    -- Phone (Telephone = code 005): one slot per member, usage/preference not sent
    INSERT INTO MDM_IGR.PHONE
        (SRC_SYSTEM, SRC_PKEY, ROW_PKEY, SRC_LAST_UPDATE_DTM, PHONE_NUMBER, PHONE_TYP,
         ETL_LOAD_DTM, IGR_ACTION)
    SELECT ''ttf'', a.SRC_PKEY, a.SRC_PKEY || ''|Member|Telephone'', s.SRC_LUD, s.PHONE_NUMBER, ''005'',
           :run_ts, a.IGR_ACTION
      FROM MDM_STG.WRK_MBR_TTF_ACTION a
      JOIN MDM_STG.WRK_MBR_TTF_SRC s ON s.SRC_PKEY = a.SRC_PKEY
     WHERE a.IGR_ACTION IN (''INSERT'', ''UPDATE'', ''REACTIVATE'')
       AND s.PHONE_NUMBER IS NOT NULL;

    -- Phone slot gone for a member that is still active and changed: delete that child
    INSERT INTO MDM_IGR.PHONE
        (SRC_SYSTEM, SRC_PKEY, ROW_PKEY, SRC_LAST_UPDATE_DTM, ETL_LOAD_DTM, IGR_ACTION)
    SELECT ''ttf'', a.SRC_PKEY, a.E_PHN_PKEY, :run_ts, :run_ts, ''DELETE''
      FROM MDM_STG.WRK_MBR_TTF_ACTION a
      JOIN MDM_STG.WRK_MBR_TTF_SRC s ON s.SRC_PKEY = a.SRC_PKEY
     WHERE a.IGR_ACTION = ''UPDATE'' AND a.E_PHN_PKEY IS NOT NULL AND s.PHONE_NUMBER IS NULL;

    COMMIT;

    -- COUNT_IF returns NULL on an empty set (e.g. nothing changed) -> COALESCE so the summary is never NULL
    SELECT COALESCE(COUNT_IF(IGR_ACTION = ''INSERT''), 0), COALESCE(COUNT_IF(IGR_ACTION = ''UPDATE''), 0),
           COALESCE(COUNT_IF(IGR_ACTION = ''REACTIVATE''), 0), COALESCE(COUNT_IF(IGR_ACTION = ''DELETE''), 0)
      INTO :n_ins, :n_upd, :n_rea, :n_del
      FROM MDM_IGR.MEMBER WHERE SRC_SYSTEM = ''ttf'';
    SELECT COUNT(*) INTO :n_aid FROM MDM_IGR.ALTERNATE_ID WHERE SRC_SYSTEM = ''ttf'';
    SELECT COUNT(*) INTO :n_phn FROM MDM_IGR.PHONE        WHERE SRC_SYSTEM = ''ttf'';

    RETURN ''SP_STG_MDM_MBR_TTF '' || TO_VARCHAR(:run_ts, ''YYYY-MM-DD HH24:MI:SS'')
        || '' staged='' || n_src || '' insert='' || n_ins || '' update='' || n_upd
        || '' reactivate='' || n_rea || '' delete='' || n_del
        || '' alternate_id_rows='' || n_aid || '' phone_rows='' || n_phn;
EXCEPTION
    WHEN OTHER THEN
        ROLLBACK;
        RAISE;
END;
';

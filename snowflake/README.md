# Snowflake DDL - MDM schemas (live export 2026-12-31)

Snowflake only. Exported from the live mock database with `GET_DDL` on 2026-12-31 after the timestamp
and date clean-up, with every database name removed. Run the files in sequence-number order.

## Target database

Every file starts with the same two lines:

```sql
SET TARGET_DB = 'DPMAS';  -- the only line to change (Muse mock = MDM_MOCK_DEV)
USE DATABASE IDENTIFIER($TARGET_DB);
```

Nothing else names a database. Tables, the view and the procedures use `SCHEMA.TABLE` only.

The four procedures are `EXECUTE AS CALLER`, so their unqualified names resolve to the CALLER's
session database. Call them from a session whose database is DPMAS (the IDMC connection, Ops UI and
BDD harness all set it), for example `USE DATABASE DPMAS; CALL MDM_EGR.SP_EGR_LOAD('ttf');`.
With no session database they fail; they never touch another database by accident.

| File | Contents |
|------|----------|
| 001_create_schemas.sql | CREATE SCHEMA IF NOT EXISTS for the 6 schemas |
| 002_MDM_MOCK_DATA_TTF_tables.sql | TTF source tables (4) |
| 003_MDM_MOCK_DATA_TKDS_tables.sql | TKDS (ECI) source tables (8) |
| 004_MDM_LDG_tables.sql | Landing tables, all sources (12) |
| 005_MDM_STG_tables.sql | Staging tables, all sources (11) |
| 006_MDM_IGR_tables.sql | Ingress tables (6) and PDQ_* pre data quality copies (6) |
| 007_MDM_EGR_tables.sql | Egress snapshots, *_HIST, WRK_* deltas, EVT_MEMBER (29) |
| 008_MDM_OPS_tables.sql | EVT_PROCESSED, UI_ACTION_LOG (2) |
| 009_MDM_EGR_views.sql | MEMBER_XREF (1) |
| 010_MDM_STG_procedures.sql | SP_STG_MDM_MBR_TTF() (writes MDM_IGR.PDQ_*), SP_STG_MDM_MBR_TTF_APPLY_DQ() (copies PDQ_* to MDM_IGR.*) |
| 011_MDM_EGR_procedures.sql | SP_EGR_LOAD(VARCHAR), SP_EVT_LOAD() |

Totals: 78 tables, 1 view, 4 stored procedures.

## TTF chain and the PDQ_* tables (2026-12-31)

```
landing (IDMC tf_Ldg_MDM_CDI_TTF)        -> MDM_LDG.LDG_TTF_*
CALL MDM_STG.SP_STG_MDM_MBR_TTF();        -> MDM_IGR.PDQ_MEMBER / PDQ_ALTERNATE_ID / PDQ_PHONE
CALL MDM_STG.SP_STG_MDM_MBR_TTF_APPLY_DQ(); -> MDM_IGR.MEMBER / ALTERNATE_ID / PHONE (+ X_ADDRESS, EMAIL, ALTERNATE_NAME)
ingress job jb_Igr_MDM_MBR_TTF            -> Business 360
```

Staging no longer writes the ingress tables. The Data Quality mappings (IDMC CDI jobs, not built yet) will
read `PDQ_*`, apply DQ rules and filters, and write the ingress tables. Until they exist, `SP_STG_MDM_MBR_TTF_APPLY_DQ()`
copies the ttf rows across unchanged (delete ttf rows, insert from `PDQ_*`, one transaction). It leaves the
`PDQ_*` rows in place; the next staging run clears them. TTF only: each source gets its own APPLY_DQ.

Office: re-run `010_MDM_STG_procedures.sql`, then `012_grants.sql` (the DROP removes the procedure grants;
012 grants USAGE on ALL procedures in MDM_STG, which covers the new one).

## Type rules

- Event times: `TIMESTAMP_TZ(0)` - whole seconds, no fractions. Defaults are
  `CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())` cast to `TIMESTAMP_TZ(0)` (DST-aware Central time).
- Calendar dates: `DATE` - no hours, minutes or seconds. Includes BIRTH_DATE, DEATH_DATE, EFFECTIVE_*_DATE,
  SRC_LAST_UPDATE_DATE, DOB, REPORTFORDATE, SUBMITDATE, INACTIVEDATE, DATE_INACTIVE and the ECI case dates
  (ELIG/INTAKE/DISPOSITION/EXIT/END/CANCEL/PHYSICAL/TRANSFER_IN/TRANSFER_OUT_DATE).
- No `TIMESTAMP_NTZ` anywhere.

## Notes

- Every CREATE is preceded by an explicit `DROP TABLE/VIEW/PROCEDURE IF EXISTS`. Running a file against an
  existing schema DROPS those objects: their data AND their grants are gone. Re-grant after applying with `012_grants.sql` (run `tools/sf_priv_check.py` to see what is missing).
- Backup tables `BKP_*_20261225` are excluded on purpose.
- Data in the mock is masked/synthetic only.

## Grants: 012_grants.sql

Run LAST, after 001-011, and again whenever a file is re-applied. Grants go to the service account's
wrapping role `_DPMAS_EIM_MDM_ETL_SVC_AR` (Snowflake grants to roles, not users): USAGE on DPMAS, ALL on
the 6 schemas, ALL on every table and view, USAGE on every procedure, plus FUTURE grants so tables
re-created later are granted automatically. Run it as the schema-owning role or a role with MANAGE
GRANTS (e.g. SECURITYADMIN); FUTURE grants need MANAGE GRANTS. Fill in the warehouse line.

## Privilege check: tools/sf_priv_check.py

Read-only check that a login (e.g. the common service account) can run the whole pipeline. Walks every
role and database role granted to the user, compares against what each step needs (USAGE on DPMAS, the 6
schemas and the 3 procedures; SELECT/INSERT/UPDATE/DELETE/TRUNCATE on the tables; CREATE TABLE on MDM_STG
and MDM_EGR), runs SELECT COUNT(*) probes and creates+drops a TEMPORARY table in MDM_STG and MDM_EGR.
Prints PASS / MISSING per item and writes everything to `sf_priv_check_<timestamp>.log`.

```powershell
pip install snowflake-connector-python
$env:SF_ACCOUNT   = "<orgname-acctname>"
$env:SF_USER      = "<service account>"
$env:SF_WAREHOUSE = "<warehouse>"
$env:SF_DATABASE  = "DPMAS"
# key pair:  $env:SF_PRIVATE_KEY_FILE = "C:\path\key.p8"   (else it prompts for the password, never logged)
python .\tools\sf_priv_check.py
```

## Source schema

In DPMAS the TTF and TKDS (ECI) mock source tables live in ONE schema, `MDM_MOCK_DATA` (Muse's mock keeps them in
schemas `TTF` and `TKDS`). Files 002/003 create them there; skip them if the office already loaded those tables.
The checker reads `SF_SOURCE_SCHEMA` (default `MDM_MOCK_DATA`).

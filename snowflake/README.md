# Snowflake DDL - MDM_MOCK_DEV (live export 2026-12-31)

Snowflake only. Exported straight from the live mock database `MDM_MOCK_DEV` with `GET_DDL`
on 2026-12-31 after the timestamp and date clean-up. Run the files in sequence-number order.

| File | Contents |
|------|----------|
| 001_create_schemas.sql | CREATE SCHEMA IF NOT EXISTS for the 7 schemas |
| 002_TTF_tables.sql | TTF source tables (4) |
| 003_TKDS_tables.sql | TKDS (ECI) source tables (8) |
| 004_MDM_LDG_tables.sql | Landing tables, all sources (12) |
| 005_MDM_STG_tables.sql | Staging tables, all sources (11) |
| 006_MDM_IGR_tables.sql | Ingress tables (6) and PDQ_* pre data quality copies (6) |
| 007_MDM_EGR_tables.sql | Egress snapshots, *_HIST, WRK_* deltas, EVT_MEMBER (29) |
| 008_MDM_OPS_tables.sql | EVT_PROCESSED, UI_ACTION_LOG (2) |
| 009_MDM_EGR_views.sql | MEMBER_XREF (1) |
| 010_MDM_STG_procedures.sql | SP_STG_MDM_MBR_TTF() |
| 011_MDM_EGR_procedures.sql | SP_EGR_LOAD(VARCHAR), SP_EVT_LOAD() |

Totals: 78 tables, 1 view, 3 stored procedures.

## Type rules

- Event times: `TIMESTAMP_TZ(0)` - whole seconds, no fractions. Defaults are
  `CONVERT_TIMEZONE('America/Chicago', CURRENT_TIMESTAMP())` cast to `TIMESTAMP_TZ(0)` (DST-aware Central time).
- Calendar dates: `DATE` - no hours, minutes or seconds. Includes BIRTH_DATE, DEATH_DATE, EFFECTIVE_*_DATE,
  SRC_LAST_UPDATE_DATE, DOB, REPORTFORDATE, SUBMITDATE, INACTIVEDATE, DATE_INACTIVE and the ECI case dates
  (ELIG/INTAKE/DISPOSITION/EXIT/END/CANCEL/PHYSICAL/TRANSFER_IN/TRANSFER_OUT_DATE).
- No `TIMESTAMP_NTZ` anywhere.

## Notes

- `GET_DDL` writes `create or replace TABLE`. Running a file against an existing schema DROPS that table's data.
- Backup tables `BKP_*_20261225` are excluded on purpose.
- Data in the mock is masked/synthetic only.

#!/usr/bin/env python3
"""
sf_priv_check.py - READ-ONLY check that a Snowflake login can run the MDM pipeline.

What it does (nothing is changed except two throw-away TEMPORARY tables, dropped at once):
  1. Who am I: user, primary role, secondary roles, warehouse, database.
  2. SHOW GRANTS TO USER, then walks every granted role (and the roles under it).
  3. Collects every privilege those roles hold on the target database, schemas, tables,
     views and procedures.
  4. Compares against what each pipeline step needs and prints PASS / MISSING per item.
  5. Live probes: SELECT COUNT(*) on a few key tables, and CREATE TEMPORARY TABLE in
     MDM_STG and MDM_EGR (the two schemas the stored procedures create tables in).
Everything printed on screen is also written to sf_priv_check_<timestamp>.log.

Install once:   pip install snowflake-connector-python

Settings come from environment variables (PowerShell:  $env:SF_USER = "MY_SVC"):
  SF_ACCOUNT        account identifier, e.g. ORGNAME-ACCTNAME        (required)
  SF_USER           login to test, e.g. the service account            (required)
  SF_DATABASE       default DPMAS
  SF_SOURCE_SCHEMA  schema holding the TTF/TKDS mock source tables, default MDM_MOCK_DATA
  SF_WAREHOUSE      warehouse to use                                   (recommended)
  SF_ROLE           role to start the session with; omit = user's default role
  Authentication, pick ONE:
  SF_PRIVATE_KEY_FILE  path to .p8 key (key-pair auth); passphrase in SF_PRIVATE_KEY_PASSPHRASE if encrypted
  SF_AUTHENTICATOR     e.g. externalbrowser (SSO)
  (neither set)        you are prompted for the password; it is never printed or logged

Run:   python sf_priv_check.py
ASCII output only.
"""
import datetime as dt
import getpass
import os
import sys
import time

try:
    import snowflake.connector
except ImportError:
    sys.exit("snowflake-connector-python is not installed. Run:  pip install snowflake-connector-python")

SRC = os.environ.get("SF_SOURCE_SCHEMA", "MDM_MOCK_DATA")  # mock source tables (TTF + TKDS)
SCHEMAS = [SRC, "MDM_LDG", "MDM_STG", "MDM_IGR", "MDM_EGR", "MDM_OPS"]
PROCS = ["MDM_STG.SP_STG_MDM_MBR_TTF", "MDM_EGR.SP_EGR_LOAD", "MDM_EGR.SP_EVT_LOAD"]
TABLE_DML = ["SELECT", "INSERT", "UPDATE", "DELETE", "TRUNCATE"]
# schema -> what the pipeline needs there (table privileges, plus CREATE TABLE where procs create work tables)
NEEDS = {
    SRC:       {"table": ["SELECT", "INSERT", "DELETE"], "create": False,
                "why": "landing reads TTF/TKDS mock tables; Ops UI seed deletes+inserts mock rows"},
    "MDM_LDG": {"table": TABLE_DML, "create": False, "why": "landing truncate+insert; staging proc reads"},
    "MDM_STG": {"table": TABLE_DML, "create": True,
                "why": "SP_STG_MDM_MBR_TTF does CREATE OR REPLACE of WRK_MBR_TTF_* here"},
    "MDM_IGR": {"table": TABLE_DML, "create": False, "why": "staging proc writes; ingress mapping reads"},
    "MDM_EGR": {"table": TABLE_DML, "create": True,
                "why": "egress WRK_*, snapshots, *_HIST, EVT_MEMBER; SP_EGR_LOAD/SP_EVT_LOAD create TEMPORARY tables"},
    "MDM_OPS": {"table": ["SELECT", "INSERT", "UPDATE", "DELETE"], "create": False,
                "why": "SP_EVT_LOAD writes EVT_PROCESSED; Ops UI writes UI_ACTION_LOG"},
}
PROBE_TABLES = [f"{SRC}.DEMOGRAPHICS", "MDM_LDG.LDG_TTF_DEMOGRAPHICS", "MDM_STG.WRK_MBR_TTF_ACTION",
                "MDM_IGR.MEMBER", "MDM_EGR.SRC_MEMBER", "MDM_EGR.WRK_MEMBER", "MDM_OPS.EVT_PROCESSED"]

STAMP = dt.datetime.now().strftime("%Y%m%d_%H%M%S")
LOG = open(f"sf_priv_check_{STAMP}.log", "w", encoding="ascii", errors="replace")
T0 = time.time()
RESULTS = []  # (status, item, detail)


def out(msg=""):
    line = f"[{time.time() - T0:6.1f}s] {msg}" if msg else ""
    print(line, flush=True)
    LOG.write(line + "\n"); LOG.flush()


def record(ok, item, detail=""):
    status = "PASS" if ok else "MISSING"
    RESULTS.append((status, item, detail))
    out(f"  {status:<7} {item}{('  - ' + detail) if detail else ''}")


def connect():
    acct, user = os.environ.get("SF_ACCOUNT"), os.environ.get("SF_USER")
    if not acct or not user:
        sys.exit("Set SF_ACCOUNT and SF_USER first (see the top of this file).")
    kw = dict(account=acct, user=user, database=os.environ.get("SF_DATABASE", "DPMAS"),
              session_parameters={"QUERY_TAG": "sf_priv_check", "TIMEZONE": "America/Chicago"})
    if os.environ.get("SF_WAREHOUSE"):
        kw["warehouse"] = os.environ["SF_WAREHOUSE"]
    if os.environ.get("SF_ROLE"):
        kw["role"] = os.environ["SF_ROLE"]
    if os.environ.get("SF_PRIVATE_KEY_FILE"):
        kw["private_key_file"] = os.environ["SF_PRIVATE_KEY_FILE"]
        if os.environ.get("SF_PRIVATE_KEY_PASSPHRASE"):
            kw["private_key_file_pwd"] = os.environ["SF_PRIVATE_KEY_PASSPHRASE"]
        how = "key pair"
    elif os.environ.get("SF_AUTHENTICATOR"):
        kw["authenticator"] = os.environ["SF_AUTHENTICATOR"]
        how = kw["authenticator"]
    else:
        kw["password"] = getpass.getpass(f"Password for {user} (not shown, not logged): ")
        how = "password"
    out(f"Connecting: account={acct} user={user} database={kw['database']} auth={how}")
    return snowflake.connector.connect(**kw), kw["database"]


def rows(cur, sql):
    cur.execute(sql)
    cols = [d[0].lower() for d in cur.description]
    return [dict(zip(cols, r)) for r in cur.fetchall()]


def main():
    con, db = connect()
    cur = con.cursor()
    dbu = db.upper()

    out("")
    out("== 1. Session ==")
    me = rows(cur, "SELECT CURRENT_USER() u, CURRENT_ROLE() r, CURRENT_SECONDARY_ROLES() s, "
                   "CURRENT_WAREHOUSE() w, CURRENT_DATABASE() d")[0]
    for k, label in (("u", "user"), ("r", "primary role"), ("s", "secondary roles"),
                     ("w", "warehouse"), ("d", "database")):
        out(f"  {label:<16} {me[k]}")
    record(me["d"] is not None and str(me["d"]).upper() == dbu, f"database {dbu} usable in session",
           "" if me["d"] else "no USAGE on the database, or it does not exist")
    record(me["w"] is not None, "warehouse set", "" if me["w"] else "set SF_WAREHOUSE or a default warehouse")

    out("")
    out("== 2. Roles granted to the user (and roles under them) ==")
    user_roles = [g["role"] for g in rows(cur, f'SHOW GRANTS TO USER "{me["u"]}"')]
    out(f"  direct: {', '.join(user_roles) or '(none)'}")
    seen, todo, privs = set(), [("ROLE", r) for r in user_roles], []
    while todo:
        kind, role = todo.pop()
        if (kind, role) in seen:
            continue
        seen.add((kind, role))
        show = f'SHOW GRANTS TO ROLE "{role}"' if kind == "ROLE" else f"SHOW GRANTS TO DATABASE ROLE {role}"
        try:
            grants = rows(cur, show)
        except Exception as e:  # noqa: BLE001
            out(f"  cannot read grants of {kind.lower()} {role}: {str(e).splitlines()[0][:150]}")
            continue
        for g in grants:
            if g["granted_on"] in ("ROLE", "DATABASE_ROLE") and g["privilege"] == "USAGE":
                todo.append((g["granted_on"], g["name"]))
                out(f"  {role} inherits {g['granted_on'].lower().replace('_', ' ')} {g['name']}")
            privs.append((role, g["privilege"], g["granted_on"], g["name"]))
    out(f"  roles walked: {len(seen)}  grants read: {len(privs)}")
    for p in sorted(set(privs)):
        LOG.write(f"    GRANT {p[1]} ON {p[2]} {p[3]} TO ROLE {p[0]}\n")
    out("  (every grant is listed in the log file)")

    def has(priv, kind, name_suffix):
        # name_suffix compared without quotes, case-insensitive, matched on DB.SCHEMA[.OBJECT]
        target = f"{dbu}.{name_suffix}".upper()
        for _, p, k, n in privs:
            n2 = n.replace('"', "").upper()
            if k == kind and (p == priv or p == "OWNERSHIP" or p == "ALL") and (n2 == target or n2.startswith(target + "(")):
                return True
        return False

    out("")
    out("== 3. Database / schema level ==")
    record(any(k == "DATABASE" and n.replace('"', "").upper() == dbu and p in ("USAGE", "OWNERSHIP", "ALL")
               for _, p, k, n in privs), f"USAGE on database {dbu}")
    tables_by_schema = {}
    for s in SCHEMAS:
        record(has("USAGE", "SCHEMA", s), f"USAGE on schema {s}")
        if NEEDS[s]["create"]:
            record(has("CREATE TABLE", "SCHEMA", s), f"CREATE TABLE on schema {s}", NEEDS[s]["why"])
        try:
            tabs = rows(cur, f"SELECT TABLE_NAME, TABLE_TYPE FROM {dbu}.INFORMATION_SCHEMA.TABLES "
                             f"WHERE TABLE_SCHEMA = '{s}' ORDER BY 1")
        except Exception as e:  # noqa: BLE001
            tabs = []
            out(f"  cannot list {s}: {str(e).splitlines()[0][:150]}")
        tables_by_schema[s] = tabs
        out(f"  {s}: {len(tabs)} tables/views visible")

    out("")
    out("== 4. Table privileges per schema ==")
    for s in SCHEMAS:
        need = NEEDS[s]["table"]
        tabs = [t["table_name"] for t in tables_by_schema[s] if t["table_type"] != "VIEW"]
        if not tabs:
            record(False, f"{s}: tables", "none visible - DDL not applied yet, or no USAGE/SELECT")
            continue
        gaps = []
        for t in tabs:
            miss = [p for p in need if not has(p, "TABLE", f"{s}.{t}")]
            if miss:
                gaps.append(f"{t}({','.join(miss)})")
        record(not gaps, f"{s}: {', '.join(need)} on all {len(tabs)} tables",
               ("missing: " + "; ".join(gaps[:8]) + (" ..." if len(gaps) > 8 else "")) if gaps else NEEDS[s]["why"])
    views = [t["table_name"] for t in tables_by_schema["MDM_EGR"] if t["table_type"] == "VIEW"]
    for v in views:
        record(has("SELECT", "VIEW", f"MDM_EGR.{v}"), f"SELECT on view MDM_EGR.{v}")

    out("")
    out("== 5. Stored procedures ==")
    for p in PROCS:
        record(has("USAGE", "PROCEDURE", p), f"USAGE on procedure {p}")

    out("")
    out("== 6. Live probes ==")
    cur.execute(f"USE DATABASE {dbu}")
    for t in PROBE_TABLES:
        try:
            n = rows(cur, f"SELECT COUNT(*) n FROM {t}")[0]["n"]
            record(True, f"SELECT COUNT(*) FROM {t}", f"{n} rows")
        except Exception as e:  # noqa: BLE001
            record(False, f"SELECT COUNT(*) FROM {t}", str(e).splitlines()[0][:160])
    for s in ("MDM_STG", "MDM_EGR"):
        try:
            cur.execute(f"CREATE TEMPORARY TABLE {s}.ZZ_PRIV_CHECK_{STAMP} (X INT)")
            cur.execute(f"DROP TABLE {s}.ZZ_PRIV_CHECK_{STAMP}")
            record(True, f"CREATE TEMPORARY TABLE in {s}", "created and dropped")
        except Exception as e:  # noqa: BLE001
            record(False, f"CREATE TEMPORARY TABLE in {s}", str(e).splitlines()[0][:160])

    out("")
    out("== Summary ==")
    bad = [r for r in RESULTS if r[0] != "PASS"]
    out(f"  {len(RESULTS) - len(bad)} PASS, {len(bad)} MISSING")
    for r in bad:
        out(f"  MISSING {r[1]}{('  - ' + r[2]) if r[2] else ''}")
    out(f"  log file: {LOG.name}")
    con.close()


if __name__ == "__main__":
    try:
        main()
    except Exception as e:  # noqa: BLE001
        out(f"STOPPED: {type(e).__name__}: {str(e).splitlines()[0][:300]}")
        out(f"  log file: {LOG.name}")
        sys.exit(1)

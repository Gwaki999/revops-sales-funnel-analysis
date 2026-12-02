"""Run the full analysis with nothing but the Python standard library.

    python analysis/run_analysis.py

1. Loads the raw CRM CSVs into a local SQLite database (outputs/crm.db)
2. Runs sql/01_clean.sql to build clean tables and the `deals` view
3. Runs every named query in sql/02-07 and saves each result to outputs/<name>.csv
4. Writes docs/data.js, the cleaned deal-level data the dashboard reads
"""
from __future__ import annotations

import csv
import json
import re
import sqlite3
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"
SQL = ROOT / "sql"
OUT = ROOT / "outputs"
DOCS = ROOT / "docs"
RAW_TABLES = ["accounts", "products", "sales_teams", "sales_pipeline"]


def load_raw(con: sqlite3.Connection) -> None:
    for name in RAW_TABLES:
        with open(RAW / f"{name}.csv", newline="", encoding="utf-8-sig") as f:
            reader = csv.reader(f)
            header = next(reader)
            rows = list(reader)
        cols = ", ".join(f'"{c}" TEXT' for c in header)
        con.execute(f"DROP TABLE IF EXISTS raw_{name}")
        con.execute(f"CREATE TABLE raw_{name} ({cols})")
        con.executemany(f"INSERT INTO raw_{name} VALUES ({', '.join('?' * len(header))})", rows)
        print(f"  loaded raw_{name:<15} {len(rows):>5} rows")


def named_queries(sql_text: str) -> list[tuple[str, str]]:
    """Split a .sql file on '-- name: <query_name>' markers."""
    parts = re.split(r"^--\s*name:\s*(\w+)\s*$", sql_text, flags=re.MULTILINE)
    return [(parts[i], parts[i + 1].strip().rstrip(";")) for i in range(1, len(parts), 2)]


def save_csv(cur: sqlite3.Cursor, path: Path) -> int:
    rows = cur.fetchall()
    with open(path, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow([d[0] for d in cur.description])
        w.writerows(rows)
    return len(rows)


def export_dashboard_data(con: sqlite3.Connection) -> None:
    """Compact deal-level rows for the browser dashboard.

    Repeated text (agent, product, stage) is stored once in lookup lists and each
    deal references it by index, which keeps the file small for fast page loads.
    """
    agents = [list(r) for r in con.execute(
        "SELECT sales_agent, manager, regional_office FROM sales_teams ORDER BY sales_agent")]
    products = [list(r) for r in con.execute(
        "SELECT product, series, list_price FROM products ORDER BY list_price DESC")]
    stages = ["Won", "Lost", "Engaging", "Prospecting"]
    a_idx = {a[0]: i for i, a in enumerate(agents)}
    p_idx = {p[0]: i for i, p in enumerate(products)}
    rows = []
    for agent, product, stage, engage, close, value in con.execute(
            """SELECT sales_agent, product, deal_stage, engage_date, close_date, close_value
               FROM deals ORDER BY opportunity_id"""):
        rows.append([a_idx[agent], p_idx[product], stages.index(stage), engage, close,
                     int(value) if value is not None else None])
    payload = {"agents": agents, "products": products, "stages": stages,
               "columns": ["agent", "product", "stage", "engage_date", "close_date", "close_value"],
               "rows": rows, "as_of": "2017-12-31",
               "source": "Maven Analytics — CRM Sales Opportunities (fictitious B2B company)"}
    DOCS.mkdir(exist_ok=True)
    (DOCS / "data.js").write_text("window.CRM_DATA = " + json.dumps(payload, separators=(",", ":")) + ";\n",
                                  encoding="utf-8")
    print(f"  wrote docs/data.js ({len(rows)} deals)")


def main() -> int:
    OUT.mkdir(exist_ok=True)
    db = OUT / "crm.db"
    if db.exists():
        db.unlink()
    con = sqlite3.connect(db)

    print("1) Loading raw CSVs")
    load_raw(con)

    print("2) Cleaning (sql/01_clean.sql)")
    con.executescript((SQL / "01_clean.sql").read_text(encoding="utf-8"))

    print("3) Running analysis queries")
    for sql_file in sorted(SQL.glob("0[2-9]_*.sql")):
        for name, query in named_queries(sql_file.read_text(encoding="utf-8")):
            n = save_csv(con.execute(query), OUT / f"{name}.csv")
            print(f"  {sql_file.name:<26} {name:<32} {n:>3} rows")

    print("4) Exporting dashboard data")
    export_dashboard_data(con)
    con.close()
    print("\nDone. Results are in outputs/, dashboard data in docs/data.js")
    return 0


if __name__ == "__main__":
    sys.exit(main())

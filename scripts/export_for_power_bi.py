"""Write the finished tables to exports/ as Parquet files for Power BI. Run after dbt build."""
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parent.parent
TABLES = (
    "dim_season",
    "dim_team",
    "dim_date",
    "fct_team_matches",
    "fct_league_table",
    "fct_title_race",
    "fct_late_runs",
)


def export(db, table, target):
    path = str(target).replace("'", "''")
    db.execute(f"copy {table} to '{path}' (format parquet)")
    # Read the file back, so a type or value lost on the way stops the export.
    columns = [row[:2] for row in db.execute(f"describe {table}").fetchall()]
    exported = [row[:2] for row in db.execute(f"describe select * from '{path}'").fetchall()]
    if columns != exported:
        raise SystemExit(f"{table}: column names or types changed in the file")
    changed = db.execute(
        f"select count(*) from ((from {table} except all from '{path}') "
        f"union all (from '{path}' except all from {table}))"
    ).fetchone()[0]
    if changed:
        raise SystemExit(f"{table}: {changed} rows differ in the file")
    return db.execute(f"select count(*) from '{path}'").fetchone()[0]


if __name__ == "__main__":
    folder = ROOT / "exports"
    folder.mkdir(exist_ok=True)
    with duckdb.connect(str(ROOT / "arsenal.duckdb"), read_only=True) as connection:
        for name in TABLES:
            print(f"{name}: {export(connection, name, folder / f'{name}.parquet')} rows")

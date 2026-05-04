"""Build the warehouse: raw -> staging -> mart. Pass --analysis to run the 10 queries."""
import sys
from pathlib import Path
import duckdb

ROOT = Path(__file__).parent
DB = ROOT / "warehouse.duckdb"

def main():
    if DB.exists():
        DB.unlink()
    con = duckdb.connect(str(DB))

    print("=== raw ===")
    for name in ["customers", "cases", "payments"]:
        path = ROOT / "data" / f"{name}.csv"
        con.execute(f"""
            CREATE TABLE raw_{name} AS
            SELECT * FROM read_csv('{path}', header=true, all_varchar=true)
        """)
        n = con.execute(f"SELECT COUNT(*) FROM raw_{name}").fetchone()[0]
        print(f"  raw_{name}: {n} rows")

    print("=== staging ===")
    for f in sorted((ROOT / "sql").glob("stg_*.sql")):
        print(f"  {f.name}")
        con.execute(f.read_text())

    print("=== mart ===")
    for f in sorted((ROOT / "sql").glob("mart_*.sql")):
        print(f"  {f.name}")
        con.execute(f.read_text())

    if "--analysis" in sys.argv:
        print("=== analysis ===")
        for f in sorted((ROOT / "sql" / "analysis").glob("*.sql")):
            print(f"\n--- {f.stem} ---")
            print(con.execute(f.read_text()).fetchdf().to_string(index=False))

    print(f"\nDone. Warehouse at {DB}")


if __name__ == "__main__":
    main()

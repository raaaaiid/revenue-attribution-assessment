from __future__ import annotations
from pathlib import Path
import duckdb

ROOT = Path(__file__).resolve().parents[1]

def main() -> None:
    out = ROOT / "outputs"
    out.mkdir(exist_ok=True)
    with duckdb.connect(str(ROOT / "warehouse.duckdb"), read_only=True) as con:
        for sql_file in sorted((ROOT / "analytics").glob("*.sql")):
            query = sql_file.read_text(encoding="utf-8")
            df = con.execute(query).fetchdf()
            path = out / f"{sql_file.stem}.csv"
            df.to_csv(path, index=False)
            print(f"Wrote {path.relative_to(ROOT)} ({len(df):,} rows)")
if __name__ == "__main__": main()

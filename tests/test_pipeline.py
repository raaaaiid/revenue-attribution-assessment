from pathlib import Path
import duckdb
ROOT=Path(__file__).resolve().parents[1]

def test_source_and_attributed_totals_reconcile():
    with duckdb.connect(str(ROOT/"warehouse.duckdb"), read_only=True) as con:
        source=con.execute("select round(sum(cast(revenue_amount as decimal(18,2))),2) from raw.portfolio_revenue").fetchone()[0]
        rows=con.execute("select attribution_model, round(sum(revenue_amount),2) from marts.fct_attributed_revenue group by 1").fetchall()
    assert rows and all(amount==source for _,amount in rows)

def test_no_duplicate_attribution_per_model():
    with duckdb.connect(str(ROOT/"warehouse.duckdb"), read_only=True) as con:
        duplicates=con.execute("select count(*) from (select revenue_record_id, attribution_model, count(*) c from marts.fct_attributed_revenue group by 1,2 having c>1)").fetchone()[0]
    assert duplicates==0

def test_dirty_attribution_is_visible():
    with duckdb.connect(str(ROOT/"warehouse.duckdb"), read_only=True) as con:
        dirty=con.execute("select count(*) from intermediate.int_user_attribution where attribution_quality<>'clean'").fetchone()[0]
    assert dirty>0

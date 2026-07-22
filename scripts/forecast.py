from __future__ import annotations
from pathlib import Path
import duckdb
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]

def main() -> None:
    with duckdb.connect(str(ROOT / "warehouse.duckdb"), read_only=True) as con:
        history = con.execute("""
          select company_id, revenue_month, sum(revenue_amount)::double revenue
          from staging.stg_portfolio_revenue group by 1,2 order by 1,2
        """).fetchdf()
    rows=[]
    for company_id, group in history.groupby("company_id"):
        group=group.sort_values("revenue_month")
        last=pd.Timestamp(group["revenue_month"].max())
        trailing=list(group["revenue"].tail(3))
        for horizon in range(1,4):
            prediction=round(sum(trailing[-3:])/len(trailing[-3:]),2)
            month=last + pd.offsets.MonthBegin(horizon)
            rows.append({"company_id":company_id,"forecast_month":month.date(),"forecast_revenue":prediction,"method":"recursive_3_month_moving_average"})
            trailing.append(prediction)
    pd.DataFrame(rows).to_csv(ROOT/"outputs"/"company_revenue_forecast.csv",index=False)
    print("Wrote outputs/company_revenue_forecast.csv")
if __name__ == "__main__": main()

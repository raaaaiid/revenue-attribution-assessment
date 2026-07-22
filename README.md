# Cross-Portfolio Revenue Attribution & Forecasting Pipeline

A reproducible local analytics platform built with Python, DuckDB, dbt, SQL, and pytest. It ingests all four source files, validates them, models first-touch and last-touch attribution, reconciles revenue to the cent, produces the five requested analyses, and generates a three-month company forecast.

## Quick start

```bash
python3.10 -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
python orchestration/pipeline.py
```

Or run each stage from VS Code's terminal:

```bash
python -m src.ingest --config config/settings.yml
python -m src.validate --config config/settings.yml
dbt build --project-dir dbt --profiles-dir dbt
python scripts/run_analytics.py
python scripts/forecast.py
pytest -q
```

Validated locally: **35/35 dbt models/tests pass and 3/3 pytest tests pass**. The source revenue and each attribution model reconcile independently to **$4,011,694.74**.

## Architecture

```text
CSV / JSON seed files
        |
        v
Python ingestion + file hashes + audit log
        |
        v
DuckDB raw schema
        |
        +--> Python source validation --> outputs/validation_report.json
        |
        v
 dbt staging views
(clean types, nulls, casing, dates)
        |
        v
 dbt intermediate models
(user attribution resolution + revenue stitching)
        |
        +------------------------------+
        |                              |
        v                              v
first-touch model                last-touch model
        |                              |
        +---------------+--------------+
                        v
                dbt marts/dimensions
                        |
        +---------------+----------------+
        |               |                |
        v               v                v
analytics CSVs    3-month forecast   executive memo
```

## Data model

- `raw.*`: exact source copies plus `_ingestion_audit` with SHA-256 and row counts.
- `staging.stg_*`: typed, normalized, source-specific views.
- `intermediate.int_user_attribution`: one row per user, resolved channels and explicit quality categories.
- `intermediate.int_revenue_attribution`: exactly two rows per source revenue row—one per attribution model.
- `marts.fct_attributed_revenue`: revenue-grain attribution fact.
- `marts.fct_content_performance`: monthly channel engagement.
- `marts.fct_campaign_roi`: campaign spend, attributed revenue, efficiency, acquired users, CAC.
- `marts.dim_channel`, `dim_company`, `dim_user_cohort`, `dim_time`: requested dimensions.

## Attribution judgment

### Last-touch

Credits each revenue row to the final known channel before signup. Resolution precedence is:

1. `last_touch_channel`
2. `utm_source`
3. referral evidence
4. `unattributed`

This is the better model for campaign optimization because it reflects the channel closest to conversion. Its weakness is that it over-rewards closing channels and ignores discovery.

### First-touch

Credits each revenue row to `first_touch_channel`, preserving the content item attached to that first interaction. It is more useful for understanding demand creation, but can over-credit a channel encountered long before conversion.

### Dirty records are retained

No user is discarded for missing or contradictory tracking. Every user receives a visible `attribution_quality` value:

- `clean`
- `first_last_conflict`
- `referral_utm_conflict`
- `missing_utm_source`
- `missing_all_attribution`

Campaign quality is also explicit: valid, missing, unknown, or target-company mismatch. This prevents apparently clean dashboards from hiding the exact records that create model uncertainty.

## Double-count prevention and reconciliation

Revenue is the atomic fact. The pipeline joins each revenue row to exactly one user record and emits one row per attribution model. Campaign attribution uses one signup campaign per user; it does not join revenue directly to multiple content or campaign rows. Tests enforce:

- no duplicate `(revenue_record_id, attribution_model)`
- exactly two attribution rows per source revenue row
- attributed revenue never exceeds source revenue
- each model equals source revenue to the cent
- source/user/content referential integrity

## Forecasting

`outputs/company_revenue_forecast.csv` uses a recursive three-month moving average by company. Month 1 is the mean of the latest three actual months; later horizons feed prior predictions back into the rolling window.

This is deliberately simple and transparent. It will break down with seasonality, pricing changes, acquisitions, sudden churn, campaigns with delayed impact, or a structural trend. In production I would backtest against naive and seasonal baselines, add prediction intervals, and only move to ETS/ARIMA/Prophet after enough history exists.

## Outputs

- `outputs/01_channel_revenue_ranking.csv`
- `outputs/02_campaign_roi.csv`
- `outputs/03_cac_by_channel_company.csv`
- `outputs/04_cohort_retention.csv`
- `outputs/05_monthly_channel_trend.csv`
- `outputs/company_revenue_forecast.csv`
- `outputs/validation_report.json`
- `docs/executive_one_pager.md`
- `docs/loom_script.md`

## Productionization path

For BigQuery, replace the DuckDB profile and ingestion target while keeping the dbt model contracts. Raw files would land in object storage, loads would be idempotent by file hash, facts partitioned by revenue month and clustered by company/channel, secrets supplied by workload identity, and orchestration run through Airflow with retries, SLAs, freshness checks, and alerting. CI would execute source validation, `dbt build`, and pytest against an isolated schema before deployment.

## Assumptions

- Revenue belongs to the user/company pair supplied by the revenue source.
- Signup attribution remains fixed for later recurring revenue; no post-signup re-attribution is attempted.
- A signup has at most one campaign identifier, so campaign revenue is not fractionally shared.
- Organic and referral have no direct campaign spend; their CAC is therefore not comparable without broader cost allocation.
- Campaign ROI excludes missing/invalid campaign mappings rather than assigning spend speculatively.

## Future improvements

Add event-level touchstream data, campaign-click timestamps, identity stitching, configurable attribution windows, linear/time-decay models, backtested forecasts, dbt exposures/lineage docs, anomaly alerts, and a dashboard with attribution-model toggles.

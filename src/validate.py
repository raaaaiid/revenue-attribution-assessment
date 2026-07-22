from __future__ import annotations

import argparse
import json
from pathlib import Path
import duckdb

from .common import load_config, project_root


def run_validation(config_path: str) -> dict:
    cfg = load_config(config_path)
    root = project_root()
    db_path = root / cfg["database_path"]
    out_path = root / cfg["validation_output"]
    checks: list[dict] = []

    def add(name: str, failures: int, severity: str = "error", detail: str = "") -> None:
        checks.append({"name": name, "failures": int(failures), "severity": severity, "passed": failures == 0, "detail": detail})

    with duckdb.connect(str(db_path), read_only=False) as con:
        add("revenue_user_referential_integrity", con.execute("select count(*) from raw.portfolio_revenue r left join raw.user_signups u using(user_id) where u.user_id is null").fetchone()[0])
        add("revenue_company_matches_signup", con.execute("select count(*) from raw.portfolio_revenue r join raw.user_signups u using(user_id) where r.company_id <> u.company_id").fetchone()[0])
        add("signup_content_referential_integrity", con.execute("""select count(*) from raw.user_signups u left join raw.content_performance c1 on u.first_touch_content_id=c1.content_id left join raw.content_performance c2 on u.last_touch_content_id=c2.content_id where (u.first_touch_content_id is not null and c1.content_id is null) or (u.last_touch_content_id is not null and c2.content_id is null)""").fetchone()[0])
        add("revenue_not_before_signup_month", con.execute("select count(*) from raw.portfolio_revenue r join raw.user_signups u using(user_id) where strptime(r.revenue_month, '%Y-%m') < date_trunc('month', cast(u.signup_date as date))").fetchone()[0])
        add("campaign_date_order", con.execute("select count(*) from raw.campaign_metadata where cast(end_date as date) < cast(start_date as date)").fetchone()[0])
        add("content_clicks_do_not_exceed_views", con.execute("select count(*) from raw.content_performance where clicks > views or clicks < 0 or views < 0").fetchone()[0])
        add("unknown_signup_campaign", con.execute("select count(*) from raw.user_signups u left join raw.campaign_metadata c on u.utm_campaign=c.utm_campaign where u.utm_campaign is not null and trim(u.utm_campaign)<>'' and c.utm_campaign is null").fetchone()[0], "warning", "Unknown campaigns are retained as an explicit attribution-quality category.")
        add("utm_channel_conflict", con.execute("select count(*) from raw.user_signups where utm_source is not null and lower(utm_source) not in (lower(last_touch_channel), 'referral')").fetchone()[0], "warning", "Conflicts are retained and surfaced; they are not dropped.")

    report = {"summary": {"checks": len(checks), "errors": sum(1 for c in checks if c["severity"] == "error" and not c["passed"]), "warnings": sum(1 for c in checks if c["severity"] == "warning" and not c["passed"])}, "checks": checks}
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    if report["summary"]["errors"]:
        raise SystemExit(f"Validation failed: {report['summary']}")
    print(json.dumps(report["summary"], indent=2))
    return report


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", default="config/settings.yml")
    args = parser.parse_args()
    run_validation(args.config)

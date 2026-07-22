PYTHON ?= python
DBT := dbt --project-dir dbt --profiles-dir dbt

.PHONY: setup ingest validate dbt-build analytics forecast test run clean
setup:
	$(PYTHON) -m pip install -r requirements.txt

ingest:
	$(PYTHON) -m src.ingest --config config/settings.yml

validate:
	$(PYTHON) -m src.validate --config config/settings.yml

dbt-build:
	$(DBT) build

analytics:
	$(PYTHON) scripts/run_analytics.py

forecast:
	$(PYTHON) scripts/forecast.py

test:
	pytest -q

run: ingest validate dbt-build analytics forecast test

clean:
	rm -f warehouse.duckdb warehouse.duckdb.wal
	rm -rf dbt/target dbt/logs .pytest_cache
	rm -f outputs/*.csv

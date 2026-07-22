"""Optional lightweight orchestration entrypoint for local/CI execution."""
from __future__ import annotations
import subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
STEPS=[
 ["python","-m","src.ingest","--config","config/settings.yml"],
 ["python","-m","src.validate","--config","config/settings.yml"],
 ["dbt","build","--project-dir","dbt","--profiles-dir","dbt"],
 ["python","scripts/run_analytics.py"],
 ["python","scripts/forecast.py"],
 ["pytest","-q"],
]
def main():
 for step in STEPS:
  print("+", " ".join(step), flush=True)
  subprocess.run(step,cwd=ROOT,check=True)
if __name__=="__main__": main()

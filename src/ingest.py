from __future__ import annotations

import argparse
import hashlib
import logging
from pathlib import Path

import duckdb

from .common import load_config, project_root

LOGGER = logging.getLogger(__name__)


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def ingest(config_path: str) -> None:
    cfg = load_config(config_path)
    root = project_root()
    db_path = root / cfg["database_path"]
    input_dir = root / cfg["input_dir"]
    raw_schema = cfg["raw_schema"]

    with duckdb.connect(str(db_path)) as con:
        con.execute(f"create schema if not exists {raw_schema}")
        con.execute(f"""
            create table if not exists {raw_schema}._ingestion_audit (
                source_name varchar,
                source_file varchar,
                file_sha256 varchar,
                row_count bigint,
                loaded_at timestamp default current_timestamp
            )
        """)

        for source_name, source in cfg["sources"].items():
            path = input_dir / source["file"]
            if not path.exists():
                raise FileNotFoundError(f"Missing input: {path}")
            escaped = str(path).replace("'", "''")
            reader = (
                f"read_csv_auto('{escaped}', header=true, all_varchar=false, nullstr=['', 'null', 'None'])"
                if source["format"] == "csv"
                else f"read_json_auto('{escaped}', format='array')"
            )
            con.execute(f"create or replace table {raw_schema}.{source_name} as select * from {reader}")
            row_count = con.execute(f"select count(*) from {raw_schema}.{source_name}").fetchone()[0]
            file_hash = sha256(path)
            con.execute(
                f"insert into {raw_schema}._ingestion_audit(source_name, source_file, file_sha256, row_count) values (?, ?, ?, ?)",
                [source_name, source["file"], file_hash, row_count],
            )
            LOGGER.info("Loaded %s rows into %s.%s", row_count, raw_schema, source_name)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", default="config/settings.yml")
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    ingest(args.config)

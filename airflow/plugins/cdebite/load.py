"""Load one Parquet file from the raw bucket into its raw_data table (idempotent).

Tables are created beforehand from sql/raw_data/*.sql.
"""
import logging
import re
from datetime import datetime, timezone

from cdebite.common import get_param, log_run, query_value, run_sql, run_sql_batch

log = logging.getLogger(__name__)


def load_to_redshift(source, ingest_date, mode, run_id, dag_id="manual", task_id="manual"):
    """mode="partition": replace one _ingest_date (Frankfurt).
    mode="full":      replace the whole table (Sheets, DB).
    """
    started_at = datetime.now(timezone.utc)

    # Safety: these values go into SQL text, so allow only expected shapes
    if mode not in ("partition", "full"):
        raise ValueError(f"Unknown mode: {mode}")
    if not re.fullmatch(r"[a-z0-9_]+", source):
        raise ValueError(f"Bad source name: {source}")
    datetime.strptime(ingest_date, "%Y-%m-%d")         # raises if not YYYY-MM-DD

    table = f"raw_data.{source}"
    tmp = f"raw_data.{source}__tmp"
    s3_path = (f"s3://{get_param('config/raw_bucket')}"
               f"/source={source}/ingest_date={ingest_date}/part-0000.parquet")
    log.info("Loading %s into %s (mode=%s)", s3_path, table, mode)

    try:
        # 1. Empty temp table: same columns as the table, minus _loaded_at
        run_sql(f"DROP TABLE IF EXISTS {tmp}")
        run_sql(f"CREATE TABLE {tmp} AS SELECT * FROM {table} WHERE 1 = 0")
        run_sql(f"ALTER TABLE {tmp} DROP COLUMN _loaded_at")

        if mode == "partition":
            delete_sql = f"DELETE FROM {table} WHERE _ingest_date = '{ingest_date}'"
        else:
            delete_sql = f"DELETE FROM {table}"

        # 2. One transaction: all or nothing
        run_sql_batch([
            f"COPY {tmp} FROM '{s3_path}' IAM_ROLE default FORMAT AS PARQUET",
            delete_sql,
            f"INSERT INTO {table} SELECT *, GETDATE() FROM {tmp}",
            f"DROP TABLE {tmp}",
        ])

        # 3. Count what is now in the table for that day
        rows_loaded = query_value(
            f"SELECT COUNT(*) FROM {table} WHERE _ingest_date = '{ingest_date}'")
        log.info("Loaded %d rows into %s", rows_loaded, table)

    except Exception as error:
        log.exception("Load failed for %s %s", source, ingest_date)
        log_run(run_id, dag_id, task_id, source, ingest_date, "failed", started_at,
                s3_path=s3_path, error_message=str(error))
        raise

    log_run(run_id, dag_id, task_id, source, ingest_date, "success", started_at,
            s3_path=s3_path, rows_loaded=rows_loaded)
    return rows_loaded
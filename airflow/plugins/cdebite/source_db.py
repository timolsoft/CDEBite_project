
from datetime import datetime, timezone

import pandas as pd
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL

from cdebite.common import add_audit_columns, get_param, log_run, write_parquet_to_s3

SCHEMA = "cde_capstone_project"
TABLES = ["couriers", "order_items", "orders", "payments", "restaurants", "users"]


def db_engine():
    """SQLAlchemy engine for the source DB (settings from SSM)."""
    url = URL.create(
        "postgresql+psycopg2",
        username=get_param("source_db/username"),
        password=get_param("source_db/password", decrypt=True),
        host=get_param("source_db/host"),
        port=int(get_param("source_db/port")),
        database=get_param("source_db/database"),
    )
    return create_engine(url, pool_pre_ping=True)


def extract_table(table, ingest_date, run_id, dag_id="manual", task_id="manual"):
    """Copy one whole table into our raw bucket."""
    if table not in TABLES:
        raise ValueError(f"Unknown table: {table}")

    started_at = datetime.now(timezone.utc)
    source = f"db_{table}"

    try:
        with db_engine().connect() as conn:
            df = pd.read_sql(text(f"SELECT * FROM {SCHEMA}.{table}"), conn)
        df = add_audit_columns(df, ingest_date, run_id)
        s3_path = write_parquet_to_s3(df, source, ingest_date)

    except Exception as error:
        log_run(run_id, dag_id, task_id, source, ingest_date, "failed", started_at,
                error_message=str(error))
        raise

    log_run(run_id, dag_id, task_id, source, ingest_date, "success", started_at,
            s3_path=s3_path, rows_extracted=len(df))
    return s3_path
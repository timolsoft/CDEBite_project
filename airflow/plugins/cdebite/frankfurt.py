
import logging
import io
from datetime import datetime, timezone

import boto3
import pandas as pd

from cdebite.common import add_audit_columns, get_param, log_run, write_parquet_to_s3

log = logging.getLogger(__name__)
DATASETS = ["app_events", "driver_gps_pings"]


def partner_s3():
    """S3 client that acts as the PARTNER's user (their keys, from SSM)."""
    return boto3.client(
        "s3",
        region_name=get_param("frankfurt/region"),
        aws_access_key_id=get_param("frankfurt/access_key_id", decrypt=True),
        aws_secret_access_key=get_param("frankfurt/secret_access_key", decrypt=True),
    )


def partner_key(dataset, ingest_date):
    """'2026-10-03' -> 'cdebite/app_events/year=2026/month=10/day=03/part-000.snappy.parquet'"""
    year, month, day = ingest_date.split("-")
    prefix = get_param("frankfurt/prefix")
    return f"{prefix}{dataset}/year={year}/month={month}/day={day}/part-000.snappy.parquet"


def extract_frankfurt(dataset, ingest_date, run_id, dag_id="manual", task_id="manual"):
    """Copy one day of one dataset from the partner into our raw bucket."""
    started_at = datetime.now(timezone.utc)
    log.info("Starting  %s for %s", dataset, ingest_date)

    try:
        key = partner_key(dataset, ingest_date)
        log.info("Downloading partner file %s", key)
        body = partner_s3().get_object(Bucket=get_param("frankfurt/bucket"), Key=key)["Body"].read()

        df = pd.read_parquet(io.BytesIO(body))
        log.info("read %d rows, %d columns", len(df), len(df.columns))
        df = add_audit_columns(df, ingest_date, run_id)
        s3_path = write_parquet_to_s3(df, dataset, ingest_date)
        log.info("Wrote %s", s3_path)

    except Exception as error:
        log.exception("Extract failed for %s %s", dataset, ingest_date)
        log_run(run_id, dag_id, task_id, dataset, ingest_date, "failed", started_at,
                error_message=str(error))
        raise   # re-raise, so Airflow marks the task as failed

    log_run(run_id, dag_id, task_id, dataset, ingest_date, "success", started_at,
            s3_path=s3_path, rows_extracted=len(df))
    return s3_path
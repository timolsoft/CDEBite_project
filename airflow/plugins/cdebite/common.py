
import os
from functools import lru_cache
from datetime import datetime, timezone
import re
import io

import boto3

ENV = os.getenv("CDEBITE_ENV", "dev")
REGION = os.getenv("AWS_DEFAULT_REGION", "eu-west-2")


@lru_cache(maxsize=None)
def _ssm():
    """One SSM client per process (created on first use)."""
    return boto3.client("ssm", region_name=REGION)


@lru_cache(maxsize=None)
def get_param(path: str, decrypt: bool = False) -> str:
    
    resp = _ssm().get_parameter(Name=f"/cdebite/{ENV}/{path}", WithDecryption=decrypt)
    return resp["Parameter"]["Value"]

def add_audit_columns(df, ingest_date, run_id):
    """Add the 3 audit columns to a DataFrame and return it."""
    df = df.copy()
    df.columns = [clean_column_name(c) for c in df.columns]
    df = df.astype("string")
    df["_ingest_date"] = ingest_date
    df["_extracted_at"] = datetime.now(timezone.utc).isoformat()
    df["_run_id"] = run_id

    return df

def clean_column_name(name):
    """'Refund Amount (£) ' -> 'refund_amount'"""
    name = str(name).strip().lower()           # remove outer spaces, lowercase
    name = re.sub(r"[^a-z0-9]+", "_", name)    # anything not a letter/number -> _
    return name.strip("_") 

def write_parquet_to_s3(df, source, ingest_date):
    """Save df as Parquet in the raw bucket. Returns the S3 path."""
    bucket = get_param("config/raw_bucket")
    key = f"source={source}/ingest_date={ingest_date}/part-0000.parquet"

    buffer = io.BytesIO()
    df.to_parquet(buffer, index=False)

    s3 = boto3.client("s3", region_name=REGION)
    s3.put_object(Bucket=bucket, Key=key, Body=buffer.getvalue())

    return f"s3://{bucket}/{key}"
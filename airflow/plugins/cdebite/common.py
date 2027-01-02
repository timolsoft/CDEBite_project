
import os
from functools import lru_cache
from datetime import datetime, timezone
import re
import io
import time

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

def _wait_for(client, statement_id):
    """Poll the Data API until the statement finishes; raise if it failed."""
    while True:
        status = client.describe_statement(Id=statement_id)
        if status["Status"] == "FINISHED":
            return statement_id
        if status["Status"] in ("FAILED", "ABORTED"):
            raise RuntimeError(f"Redshift SQL {status['Status']}: {status.get('Error')}")
        time.sleep(2)

def run_sql(sql, params=None):
    
    client = boto3.client("redshift-data", region_name=REGION)

    sql_params = []
    for name, value in (params or {}).items():
        if value is None or value == "":
            sql = re.sub(rf":{name}\b", "NULL", sql)   # :error_message -> NULL
        else:
            sql_params.append({"name": name, "value": str(value)})

    request = {
        "WorkgroupName": get_param("config/redshift_workgroup"),
        "Database": get_param("config/redshift_database"),
        "SecretArn": get_param("config/redshift_secret_arn"),
        "Sql": sql,
    }
    if sql_params:
        request["Parameters"] = sql_params

    statement_id = client.execute_statement(**request)["Id"]
    return _wait_for(client, statement_id)
    
        
def log_run(run_id, dag_id, task_id, source, ingest_date, status, started_at,
            s3_path=None, rows_extracted=None, rows_loaded=None,       # ← new: rows_loaded
            error_message=None):
    """Write one row to audit.pipeline_runs (finished_at = now)."""
    sql = """
        INSERT INTO audit.pipeline_runs
            (run_id, dag_id, task_id, source, ingest_date, s3_path,
             rows_extracted, rows_loaded, status, error_message,          -- ← new: rows_loaded
             started_at, finished_at)
        VALUES
            (:run_id, :dag_id, :task_id, :source, :ingest_date::DATE, :s3_path,
             :rows_extracted::BIGINT, :rows_loaded::BIGINT,               -- ← new: :rows_loaded
             :status, :error_message,
             :started_at::TIMESTAMP, GETDATE())
    """
    run_sql(sql, {
        "run_id": run_id,
        "dag_id": dag_id,
        "task_id": task_id,
        "source": source,
        "ingest_date": ingest_date,
        "s3_path": s3_path,
        "rows_extracted": rows_extracted,
        "rows_loaded": rows_loaded,                                       # ← new
        "status": status,
        "error_message": error_message[:60000] if error_message else None,
        "started_at": started_at.strftime("%Y-%m-%d %H:%M:%S"),
    })
    
    
def run_sql_batch(statements):
  
    client = boto3.client("redshift-data", region_name=REGION)
    statement_id = client.batch_execute_statement(
        WorkgroupName=get_param("config/redshift_workgroup"),
        Database=get_param("config/redshift_database"),
        SecretArn=get_param("config/redshift_secret_arn"),
        Sqls=statements,
    )["Id"]
    return _wait_for(client, statement_id)

def query_value(sql):
    """Run a query that returns ONE value (e.g. a COUNT) and return it."""
    statement_id = run_sql(sql)                        # run it and wait (our helper)
    client = boto3.client("redshift-data", region_name=REGION)
    result = client.get_statement_result(Id=statement_id)
    field = result["Records"][0][0]                   # first row, first column
    return list(field.values())[0]
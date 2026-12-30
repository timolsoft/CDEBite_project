import logging
import json
from datetime import datetime, timezone

import gspread
import pandas as pd

from cdebite.common import add_audit_columns, get_param, log_run, write_parquet_to_s3

log = logging.getLogger(__name__)

SCOPES = [
    "https://www.googleapis.com/auth/spreadsheets.readonly",
    "https://www.googleapis.com/auth/drive.readonly",
]


def gsheet_client():
    """Log in to Google as the service account (key from SSM)."""
    creds = json.loads(get_param("gsheet/service_account_json", decrypt=True))
    return gspread.service_account_from_dict(creds, scopes=SCOPES)


def list_sheets():
    """Names of every spreadsheet in our Drive folder."""
    files = gsheet_client().list_spreadsheet_files(folder_id=get_param("gsheet/folder_id"))
    return [f["name"] for f in files]


def extract_gsheet(sheet_name, ingest_date, run_id, dag_id="manual", task_id="manual"):
    """Copy one whole sheet into our raw bucket."""
    started_at = datetime.now(timezone.utc)
    source = f"gsheet_{sheet_name}"
    log.info("Starting %s for %s ", source, ingest_date)

    try:
        sheet = gsheet_client().open(sheet_name, folder_id=get_param("gsheet/folder_id"))
        rows = sheet.sheet1.get_all_values()          
        log.info("Read %d rows from sheet %s", len(rows)-1, sheet_name)
        if len(rows) < 2:
            raise ValueError(f"Sheet {sheet_name} has no data rows")

        df = pd.DataFrame(rows[1:], columns=rows[0])  # row 0 = headers
        df = add_audit_columns(df, ingest_date, run_id)
        s3_path = write_parquet_to_s3(df, source, ingest_date)
        log.info("Wrote %s", s3_path)

    except Exception as error:
        log.exception("Extract failef for %s %s", source, ingest_date)
        log_run(run_id, dag_id, task_id, source, ingest_date, "failed", started_at,
                error_message=str(error))
        raise

    log_run(run_id, dag_id, task_id, source, ingest_date, "success", started_at,
            s3_path=s3_path, rows_extracted=len(df))
    return s3_path


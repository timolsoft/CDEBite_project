"""Manual: full snapshot of the static sources (Google Sheets + source DB) into the raw bucket."""
from datetime import datetime, timedelta

from airflow.plugins.cdebite.load import load_to_redshift
from airflow.sdk import dag, get_current_context, task

from cdebite.gsheet import extract_gsheet
from cdebite.source_db import TABLES, extract_table
from cdebite.load import load_to_redshift


SHEETS = [
    "marketing_campaigns_promos",
    "support_refunds_disputes",
    "courier_shifts_incentives",
    "restuarant_commission_contracts",
]


@dag(
    dag_id="extract_static_sources",
    schedule=None,                        # no schedule: triggered manually
    start_date=datetime(2026, 12, 1),
    catchup=False,
    max_active_tasks=4,                   # at most 4 extracts at once (small server)
    default_args={"retries": 2, "retry_delay": timedelta(minutes=2)},
    tags=["cdebite", "extract"],
)
def extract_static_sources():

    @task
    def extract_sheet(sheet_name):
        ctx = get_current_context()
        return extract_gsheet(sheet_name, ctx["ds"], ctx["run_id"],
                              ctx["dag"].dag_id, ctx["ti"].task_id)
    
    

    @task
    def extract_db_table(table):
        ctx = get_current_context()
        return extract_table(table, ctx["ds"], ctx["run_id"],
                              ctx["dag"].dag_id, ctx["ti"].task_id)

    @task
    def load(source):
        ctx = get_current_context()
        return load_to_redshift(source=source, ingest_date=ctx["ds"], mode="full",
                                run_id=ctx["run_id"], dag_id=ctx["dag"].dag_id,
                                task_id=ctx["ti"].task_id)
    
    
    
    
    for s in SHEETS:
       e = extract_sheet.override(task_id=f"extract_gsheet_{s}")(s)
       l = load.override(task_id=f"load_gsheet_{s}")(f"gsheet_{s}") 
       e >> l

    for t in TABLES:
        e = extract_db_table.override(task_id=f"extract_db_{t}")(t)
        l = load.override(task_id=f"load_db_{t}")(f"db_{t}")
        e >> l


extract_static_sources()
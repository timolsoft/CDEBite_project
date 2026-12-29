
from datetime import datetime, timedelta

from airflow.sdk import dag, get_current_context, task

from cdebite.frankfurt import DATASETS, extract_frankfurt


@dag(
    dag_id="extract_frankfurt_daily",
    schedule="@daily",                    
    start_date=datetime(2026, 10, 1),     
    end_date=datetime(2026, 10, 31),      
    catchup=True,                         
    max_active_runs=2,                    
    default_args={"retries": 2, "retry_delay": timedelta(minutes=2)},
    tags=["cdebite", "extract"],
)
def extract_frankfurt_daily():

    @task
    def extract(dataset):
        ctx = get_current_context()
        return extract_frankfurt(
            dataset=dataset,
            ingest_date=ctx["ds"],             # the day this run is for: "2026-10-03"
            run_id=ctx["run_id"],
            dag_id=ctx["dag"].dag_id,
            task_id=ctx["ti"].task_id,
        )

    for d in DATASETS:
        extract.override(task_id=f"extract_{d}")(d)


extract_frankfurt_daily()
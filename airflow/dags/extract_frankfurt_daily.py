"""Daily: copy one day of each Frankfurt partner dataset into the raw bucket, then load it."""
from datetime import datetime, timedelta

from airflow.sdk import dag, get_current_context, task

from cdebite.frankfurt import DATASETS, extract_frankfurt
from cdebite.load import load_to_redshift


@dag(
    dag_id="extract_frankfurt_daily",
    schedule="@daily",
    start_date=datetime(2026, 10, 1),
    end_date=datetime(2026, 10, 31),
    catchup=False,                        # backfills are triggered manually by the engineer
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
            ingest_date=ctx["ds"],
            run_id=ctx["run_id"],
            dag_id=ctx["dag"].dag_id,
            task_id=ctx["ti"].task_id,
        )

    @task
    def load(dataset):
        ctx = get_current_context()
        return load_to_redshift(
            source=dataset,
            ingest_date=ctx["ds"],
            mode="partition",
            run_id=ctx["run_id"],
            dag_id=ctx["dag"].dag_id,
            task_id=ctx["ti"].task_id,
        )

    for d in DATASETS:
        e = extract.override(task_id=f"extract_{d}")(d)
        l = load.override(task_id=f"load_{d}")(d)
        e >> l


extract_frankfurt_daily()
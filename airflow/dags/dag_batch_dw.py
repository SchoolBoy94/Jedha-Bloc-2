from airflow import DAG
from airflow.operators.python import PythonOperator
from datetime import datetime, timedelta
from scripts.etl_batch import run_batch

default_args = {
    "owner": "airflow",
    "depends_on_past": False,
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
}

with DAG(
    dag_id="stripe_batch_dw",
    start_date=datetime(2025, 8, 1),
    schedule_interval="@hourly",
    catchup=False,
    default_args=default_args,
    description="Ingestion incrémentale OLTP -> DW",
):
    PythonOperator(
        task_id="run_batch",
        python_callable=run_batch,
    )

"""DAG ЛР № 8: дождаться raw-загрузки и выполнить dbt build."""

from datetime import datetime

from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.sensors.external_task import ExternalTaskSensor

with DAG(
    dag_id="build_world_bank",
    description="Собирает staging, карантин, витрину и метрики с проверками.",
    start_date=datetime(2026, 12, 16),
    end_date=datetime(2026, 12, 16),
    schedule="@daily",
    catchup=True,
    tags=["dbt"],
    max_active_runs=1,
) as dag:
    wait_for_raw = ExternalTaskSensor(
        task_id="wait_for_raw",
        external_dag_id="ingest_raw",
        allowed_states=["success"],
        failed_states=["failed"],
        mode="reschedule",
        poke_interval=10,
        timeout=900,
    )

    # Каталог dbt смонтирован только для чтения, поэтому target и logs пишутся в /tmp.
    dbt_build = BashOperator(
        task_id="dbt_build",
        cwd="/opt/airflow/project/dbt",
        bash_command=(
            "dbt build --target-path /tmp/dbt_target --log-path /tmp/dbt_logs "
            "--vars '{\"source_ingested_on\": \"{{ ds }}\"}'"
        ),
    )

    wait_for_raw >> dbt_build

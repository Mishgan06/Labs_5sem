from datetime import datetime, timezone
from pathlib import Path
import logging

import requests
from airflow import DAG
from airflow.hooks.base import BaseHook
from airflow.operators.python import PythonOperator

DATA = Path("/opt/airflow/data")
DB = "lab_csv_airflow"
TABLES = {
    "books": (
        "book_id Int32, title String, author String, genre String, "
        "price Int32, publish_year Int32"
    ),
    "customers": (
        "customer_id Int32, name String, city String, age Int32, "
        "registration_date Date"
    ),
    "sales": (
        "sale_id Int32, book_id Int32, customer_id Int32, "
        "sale_date Date, quantity Int32"
    ),
}


def request(session, url, sql, data=None):
    response = session.post(
        url, params={"query": sql, "wait_end_of_query": "1"},
        data=data, timeout=(5, 120),
    )
    if not response.ok:
        raise RuntimeError(f"ClickHouse: {response.text[:600]}")
    return response.text.strip()


def load_table(table, columns):
    conn = BaseHook.get_connection("clickhouse_default")
    url = f"http://{conn.host}:{conn.port}/"
    target = f"{DB}.{table}"
    stage = f"{DB}.{table}_stage"
    with requests.Session() as session:
        session.auth = (conn.login, conn.password or "")
        with (DATA / f"{table}.csv").open("rb") as source:
            request(
                session, url,
                f"CREATE DATABASE IF NOT EXISTS {DB} ENGINE = Atomic",
            )
            request(session, url, f"DROP TABLE IF EXISTS {stage}")
            ddl = f"({columns}) ENGINE = MergeTree ORDER BY tuple()"
            request(session, url, f"CREATE TABLE {stage} {ddl}")
            request(
                session, url,
                f"INSERT INTO {stage} FORMAT CSVWithNames",
                data=source,
            )
            count = int(request(session, url, f"SELECT count() FROM {stage}"))
            if count == 0:
                raise ValueError(f"{table}.csv: отсутствуют строки данных")
            request(session, url, f"CREATE TABLE IF NOT EXISTS {target} {ddl}")
            request(session, url, f"EXCHANGE TABLES {target} AND {stage}")
            request(session, url, f"DROP TABLE {stage}")
            logging.info("%s: loaded rows=%s", target, count)


with DAG(
    dag_id="clickhouse_csv_upload",
    start_date=datetime(2024, 1, 1, tzinfo=timezone.utc),
    schedule=None,
    catchup=False,
    max_active_runs=1,
) as dag:
    for table, columns in TABLES.items():
        PythonOperator(
            task_id=f"load_{table}",
            python_callable=load_table,
            op_kwargs={"table": table, "columns": columns},
        )

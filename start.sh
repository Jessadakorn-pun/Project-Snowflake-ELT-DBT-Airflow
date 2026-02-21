#!/bin/bash

PROJECT_NAME="ELT-SNOWFLAKE-DBT-AIRFLOW-"
DAG_ID="dbt_snowflake_cosmos"

echo "START PROJECT $PROJECT_NAME \n"

echo "=== Step 1: Init Airflow ==="
docker-compose up airflow-init -d
sleep 5

echo ""
echo "=== Step 2: Start services ==="
docker-compose up -d
sleep 5

echo ""
echo "=== Step 3: Unpause DAG ==="
docker exec airflow-webserver airflow dags unpause $DAG_ID
sleep 5

echo ""
echo "=== Step 4: Manual trigger ==="
docker exec airflow-webserver airflow dags trigger $DAG_ID

echo ""
echo "=== Pipeline completed successfully ==="
import os
from cosmos import DbtDag, ProjectConfig, ProfileConfig, ExecutionConfig
from cosmos.profiles import SnowflakeUserPasswordProfileMapping

profile_config = ProfileConfig(
    profile_name = "elt_dbt_pipeline",
    target_name = "dev",
    profiles_yml_filepath="/opt/airflow/elt_dbt_pipeline/profiles/profiles.yml"
)

dbt_dag = DbtDag(
    project_config=ProjectConfig("/opt/airflow/elt_dbt_pipeline"),
    profile_config=profile_config,
    dag_id="dbt_snowflake_cosmos",
    schedule_interval="@daily",
)
resource "snowflake_warehouse" "dbt_wh" {
    name = "dbt_wh"
    warehouse_size = var.warehouse_size
    auto_suspend = 60
    auto_resume = true
    comment = "Warehouse for Airflow service and DBT"
}
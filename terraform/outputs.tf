output "warehouse_name" {
  value = snowflake_warehouse.dbt_wh.name
}

output "database_name" {
  value = snowflake_database.dbt_db.name
}

output "dbt_user_name" {
  value = snowflake_user.dbt_user.name
}
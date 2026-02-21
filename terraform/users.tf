resource "snowflake_user" "dbt_user" {
    name = "dbt_user"
    login_name = "dbt_user"
    password = var.dbt_user_password
    default_role = snowflake_role.dbt_role.name
    default_warehouse = snowflake_warehouse.dbt_wh.name
}
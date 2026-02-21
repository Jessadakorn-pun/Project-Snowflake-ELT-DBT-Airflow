# grant privilage to role
# grant warehouse usage to dbt role
resource "snowflake_grant_privileges_to_role" "warehouse_usage" {
  role_name  = snowflake_role.dbt_role.name
  privileges = ["USAGE"]
  on_account_object {
    object_type = "WAREHOUSE"
    object_name = snowflake_warehouse.dbt_wh.name
  }
}

# grant database usage to dbt role
resource "snowflake_grant_privileges_to_role" "database_all" {
    role_name  = snowflake_role.dbt_role.name
    privileges = ["ALL PRIVILEGES"]
    on_account_object {
        bject_type = "DATABASE"
        object_name = snowflake_database.dbt_db.name
    }
}

# grant schema usage to dbt role
resource "snowflake_grant_privileges_to_role" "schema_usage" {
  role_name  = snowflake_role.dbt_role.name
  privileges = ["USAGE", "CREATE TABLE", "CREATE VIEW", "CREATE STAGE"]
  on_schema {
    schema_name = "\"${snowflake_database.dbt_db.name}\".\"${snowflake_schema.dbt_schema.name}\""
  }
}

# grant future stages and table to dbt role
resource "snowflake_grant_privileges_to_role" "future_tables" {
  role_name  = snowflake_role.dbt_role.name
  privileges = ["SELECT"]
  on_schema_object {
    future {
      object_type_plural = "TABLES"
      in_schema          = "\"${snowflake_database.dbt_db.name}\".\"${snowflake_schema.dbt_schema.name}\""
    }
  }
}

resource "snowflake_grant_privileges_to_role" "future_stages" {
  role_name  = snowflake_role.dbt_role.name
  privileges = ["USAGE", "READ"]
  on_schema_object {
    future {
      object_type_plural = "STAGES"
      in_schema          = "\"${snowflake_database.dbt_db.name}\".\"${snowflake_schema.dbt_schema.name}\""
    }
  }
}

# assign role to user
resource "snowflake_role_grants" "dbt_role_to_dbt_user" {
  role_name = snowflake_role.dbt_role.name
  users     = [snowflake_user.dbt_user.name]
}

resource "snowflake_role_grants" "dbt_role_to_admin" {
  role_name = snowflake_role.dbt_role.name
  users     = [var.snowflake_username]
}
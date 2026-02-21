resource "snowflake_schema" "dbt_schema" {
    database = snowflake_database.dbt_db.name
    name = "dbt_schema"
    
    depends_on = [snowflake_database.dbt_db]
}
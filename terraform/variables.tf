variable "snowflake_account" {
  type        = string
  description = "Snowflake account"
}

variable "snowflake_username" {
  type        = string
  description = "Snowflake username"
}

variable "snowflake_password" {
  type        = string
  sensitive   = true
  description = "Snowflake admin password"
}

variable "dbt_user_password" {
  type        = string
  sensitive   = true
  description = "Snowflake dbt user password"
}

variable "warehouse_size" {
  type        = string
  sensitive   = true
  default     = "x-small"
  description = "Snowflake data warehouse size"
}

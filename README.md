# ELT-Snowflake-DBT-Airflow

An end-to-end ELT pipeline that provisions Snowflake infrastructure with **Terraform**, transforms raw data lake data into staging models and data marts with **dbt**, and orchestrates the entire workflow with **Apache Airflow** running on Docker.

---

## Architecture

![Architecture](./images/arch.drawio.png)

---

## Tech Stack

| Layer | Tool |
|---|---|
| Infrastructure | Terraform + Snowflake Provider |
| Data Warehouse | Snowflake |
| Transformation | dbt Core + Astronomer Cosmos |
| Orchestration | Apache Airflow 2.x |
| Metadata DB | PostgreSQL 15 |
| Containerization | Docker + Docker Compose |

---

## Project Structure

```
├── airflow/
│   ├── dags/
│   │   └── dag_dbt.py              # Airflow DAG — orchestrates dbt runs via Cosmos
│   ├── Dockerfile                  # Custom Airflow image with dbt-snowflake installed
│   └── requirements.txt            # Python dependencies (dbt-snowflake, astronomer-cosmos)
│
├── docker/                         # Airflow logs volume
│
├── elt_dbt_pipeline/               # dbt project
│   ├── models/
│   │   ├── staging/
│   │   │   ├── stg_tpch_orders.sql         # Cleans raw orders
│   │   │   ├── stg_tpch_line_items.sql     # Cleans raw line items
│   │   │   └── tpch_sources.yml            # Source definitions
│   │   └── marts/
│   │       ├── int_order_items.sql         # Intermediate — join orders + line items
│   │       ├── int_order_items_summary.sql # Intermediate — aggregated order summary
│   │       ├── fct_orders.sql              # Fact table — final data mart
│   │       └── generic_test.yml            # dbt generic tests
│   ├── macros/
│   │   └── pricing.sql                     # Reusable pricing macro
│   ├── tests/
│   │   ├── fct_orders_date_valid.sql       # Custom test — validate order dates
│   │   └── fct_orders_discount.sql         # Custom test — validate discount values
│   ├── profiles/
│   │   └── profiles.yml                    # Snowflake connection profile
│   ├── dbt_project.yml
│   └── packages.yml
│
├── terraform/                      # Snowflake infrastructure as code
│   ├── main.tf                     # Provider configuration
│   ├── variables.tf                # Input variables
│   ├── warehouse.tf                # Snowflake warehouse
│   ├── database.tf                 # Snowflake database
│   ├── schema.tf                   # Snowflake schema
│   ├── roles.tf                    # dbt role
│   ├── users.tf                    # dbt user
│   ├── grants.tf                   # Role & privilege grants
│   └── outputs.tf                  # Output values
│
├── docker-compose.yml
├── start.sh                        # Startup helper script
└── .gitignore
```

---

## Prerequisites

- [Docker](https://docs.docker.com/get-docker/) & Docker Compose
- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.0
- A Snowflake account with ACCOUNTADMIN access

---

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/your-username/Project-ELT-Snowflake-DBT-Airflow.git
cd Project-ELT-Snowflake-DBT-Airflow
```

### 2. Configure environment variables

```bash
cp .env.example .env
```

Edit `.env` with your actual values:

```env
# Airflow
AIRFLOW_FERNET_KEY=your_fernet_key_here
AIRFLOW_DB_USER=airflow
AIRFLOW_DB_PASSWORD=airflow
AIRFLOW_DB_NAME=airflow

# Snowflake
SNOWFLAKE_ACCOUNT=your_account.ap-southeast-1
SNOWFLAKE_USER=dbt_user
SNOWFLAKE_PASSWORD=your_password
SNOWFLAKE_DATABASE=DBT_DB
SNOWFLAKE_WAREHOUSE=DBT_WH
SNOWFLAKE_ROLE=DBT_ROLE
SNOWFLAKE_SCHEMA=DBT_SCHEMA
SNOWFLAKE_THREADS=4
```

> **Generate a Fernet Key:**
> ```bash
> python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"
> ```

### 3. Provision Snowflake infrastructure with Terraform

```bash
cd terraform
```

Create `terraform.tfvars` (never commit this file):

```hcl
snowflake_account    = "your_account.ap-southeast-1"
snowflake_username   = "YOUR_ADMIN_USER"
snowflake_password   = "your_admin_password"
dbt_user_password    = "your_dbt_user_password"
dbt_admin_username   = "YOUR_ADMIN_USER"
```

Then run:

```bash
terraform init
terraform plan
terraform apply
```

Terraform will provision:

| Resource | Name |
|---|---|
| Warehouse | `DBT_WH` (X-Small, auto-suspend 60s) |
| Database | `DBT_DB` |
| Schema | `DBT_SCHEMA` |
| Role | `DBT_ROLE` |
| User | `DBT_USER` |
| Grants | Warehouse, database, schema, future tables & stages |

### 4. Start the stack

```bash
cd ..
docker-compose up --build -d
```

Once all containers are healthy, open Airflow at [http://localhost:8080](http://localhost:8080)

```
Username: airflow
Password: airflow
```

### 5. Run the pipeline

Enable and trigger the `dag_dbt` DAG from the Airflow UI, or wait for the scheduled run. Cosmos will automatically generate individual Airflow tasks for each dbt model based on the dependency graph.

---

## Docker Services

| Service | Description | Port |
|---|---|---|
| `airflow-webserver` | Airflow UI | 8080 |
| `airflow-scheduler` | Schedules and executes DAG tasks | — |
| `airflow-init` | Runs DB migration and creates admin user on startup | — |
| `airflow-postgres` | PostgreSQL metadata database for Airflow | 5433 |

All services share the `snowflake-elt-dbt` Docker network.

---

## dbt Data Flow

```
[Source: TPCH]
      │
      ├── stg_tpch_orders          (staging — cleaned orders)
      └── stg_tpch_line_items      (staging — cleaned line items)
                    │
                    ▼
          int_order_items           (intermediate — joined)
                    │
                    ▼
      int_order_items_summary       (intermediate — aggregated)
                    │
                    ▼
            fct_orders              (mart — final fact table)
```

**Custom tests** validate the output:
- `fct_orders_date_valid` — ensures order dates are within valid range
- `fct_orders_discount` — ensures discount values are within expected bounds

---

## Useful Commands

```bash
# View scheduler logs
docker-compose logs -f airflow-scheduler

# Access scheduler container
docker exec -it airflow-scheduler bash

# Run dbt manually inside the container
cd /opt/airflow/elt_dbt_pipeline
dbt run --profiles-dir profiles/
dbt test --profiles-dir profiles/

# Stop all services
docker-compose down

# Stop and remove volumes (full reset)
docker-compose down -v

# Destroy Snowflake infrastructure
cd terraform && terraform destroy
```

---

## Environment Variables Reference

| Variable | Description |
|---|---|
| `AIRFLOW_FERNET_KEY` | Encryption key for Airflow connections |
| `AIRFLOW_DB_USER` | PostgreSQL username |
| `AIRFLOW_DB_PASSWORD` | PostgreSQL password |
| `AIRFLOW_DB_NAME` | PostgreSQL database name |
| `SNOWFLAKE_ACCOUNT` | Snowflake account identifier |
| `SNOWFLAKE_USER` | Snowflake login username |
| `SNOWFLAKE_PASSWORD` | Snowflake password |
| `SNOWFLAKE_DATABASE` | Target Snowflake database |
| `SNOWFLAKE_WAREHOUSE` | Snowflake compute warehouse |
| `SNOWFLAKE_ROLE` | Snowflake role for dbt |
| `SNOWFLAKE_SCHEMA` | Target schema for dbt models |
| `SNOWFLAKE_THREADS` | Number of parallel dbt threads |

---

## .gitignore Essentials

```gitignore
# Secrets
.env
terraform/terraform.tfvars

# Terraform state
terraform/*.tfstate
terraform/*.tfstate.backup
terraform/.terraform/

# Airflow logs
docker/logs/

# dbt artifacts
elt_dbt_pipeline/target/
elt_dbt_pipeline/dbt_packages/
```

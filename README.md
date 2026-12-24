# End-to-End Modern ELT Pipeline: dbt + Apache Airflow (Cosmos) + Snowflake + GitHub Actions CI/CD + Power BI + Grafana

![CI/CD](https://github.com/tuandnguyen99/dbt-airflow-snowflake-etl/actions/workflows/dbt-ci-cd.yml/badge.svg)
![Snowflake](https://img.shields.io/badge/Snowflake-29B5E8?style=flat&logo=snowflake&logoColor=white)
![dbt](https://img.shields.io/badge/dbt-FF694B?style=flat&logo=dbt&logoColor=white)
![Apache Airflow](https://img.shields.io/badge/Apache%20Airflow-017CEE?style=flat&logo=apacheairflow&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=flat&logo=powerbi&logoColor=black)
![Grafana](https://img.shields.io/badge/Grafana-F46800?style=flat&logo=grafana&logoColor=white)
![Prometheus](https://img.shields.io/badge/Prometheus-E6522C?style=flat&logo=prometheus&logoColor=white)

An end-to-end **Modern Data Stack** project featuring automated **CI/CD** with **GitHub Actions**, modular SQL transformations & data quality testing with **dbt Core**, daily orchestration via **Apache Airflow & Astronomer Cosmos**, real-time **Pipeline Observability** with **Grafana + Prometheus + StatsD**, cloud warehousing on **Snowflake** (TPC-H dataset), and a live **Hybrid Executive + Analytical Dashboard** on **Microsoft Power BI / Fabric**.

> **Live Interactive Dashboard:**
>
> [![Open Power BI Dashboard](https://img.shields.io/badge/🚀%20Open%20Live%20Dashboard-Power%20BI%20Service-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)](https://app.fabric.microsoft.com/view?r=eyJrIjoiMjJmZTcxZjEtMzY5NS00MGY4LWFmMWQtNTQ4MDg2Mzc5MjM4IiwidCI6IjM3MGZiM2I4LTMzMDYtNDg5MC05MDYzLWNjMDhiZTc4ODI1NyIsImMiOjEwfQ%3D%3D)

---

## Architecture

```text
Developer (Git / GitHub Desktop)
        │  Pull Request (feat/* → main)
        ▼
GitHub Actions CI (dbt build & data quality tests on isolated DBT_CI_PR_* schema)
        │  Merge to main (after CI passes)
        ▼
GitHub Actions CD (dbt run & dbt test → Snowflake DBT_DB.DBT_SCHEMA via dbt_role)
        │
        ├──► Apache Airflow + Astronomer Cosmos (Automated Daily Orchestration in Docker)
        │       └──► StatsD Exporter → Prometheus → Grafana (Real-Time Pipeline Observability)
        │
        ▼
Snowflake BI Semantic Views (VW_PBI_DATE · VW_PBI_ORDERS · VW_PBI_ORDER_ITEMS)
        │  Star Schema (1 → *)
        ▼
Microsoft Power BI Service (Live Interactive Hybrid Dashboard)
```

---

## Tech Stack

- **Cloud Data Warehouse:** Snowflake (`DBT_DB.DBT_SCHEMA`, least-privilege RBAC with `dbt_role` & `dbt_wh`)
- **Transformation & Testing:** dbt Core (`dbt-snowflake`, `dbt_utils`) — Staging → Intermediate → Marts
- **CI/CD Automation:** GitHub Actions (isolated PR schema testing + automated Production deployment)
- **Orchestration:** Apache Airflow & Astronomer Cosmos (`DbtDag`)
- **Containerization:** Docker & Astro CLI
- **Pipeline Observability:** Grafana, Prometheus & StatsD Exporter (with `grafana-snowflake-datasource` plugin)
- **Business Intelligence:** Microsoft Power BI Desktop & Power BI Service (Star Schema, DAX, Publish to Web)

---

## Project Structure

```text
dbt-airflow-snowflake-etl/
├── .github/
│   └── workflows/
│       └── dbt-ci-cd.yml               # GitHub Actions CI (PR test) & CD (prod deploy)
├── assets/
│   ├── airflow_cosmos_demo.png         # Airflow + Astronomer Cosmos DAG run screenshot
│   └── grafana_observability_dashboard.png  # Grafana real-time observability dashboard
├── dags/
│   ├── dbt/
│   │   └── data_pipeline_project/      # dbt models (stg, int, fct), macros, tests, profiles.yml
│   └── dbt_dag.py                      # Cosmos DbtDag orchestrating dbt models in Airflow
├── monitoring/
│   ├── docker-compose.yml              # Grafana (:3000), Prometheus (:9090), StatsD Exporter (:9125/:9102)
│   ├── prometheus.yml                  # Prometheus scrape configuration
│   ├── statsd_mapping.yml              # Airflow 3 StatsD-to-Prometheus metric mapping
│   ├── provisioning/                   # Auto-provisioned Prometheus datasource & dashboard provider
│   └── dashboards/
│       └── dbt_airflow_snowflake_dashboard.json  # Pre-built 10-panel Grafana dashboard for dbt_dag
├── powerbi/
│   ├── sales_orders_dashboard.pbit     # Power BI Template (version-controlled model & DAX)
│   ├── create_pbi_views.sql            # Snowflake SQL script for BI Star Schema views
│   └── screenshots/                    # Dashboard page previews
├── Dockerfile                          # Sets up isolated dbt virtual environment (dbt_venv)
├── requirements.txt                    # Astronomer Cosmos & Snowflake Airflow provider
├── .gitignore                          # Excludes heavy .pbix data binaries from Git
└── README.md
```

---

## CI/CD Pipeline (GitHub Actions + dbt + Snowflake)

Workflow definition: [`.github/workflows/dbt-ci-cd.yml`](.github/workflows/dbt-ci-cd.yml)

| Stage | Trigger | Target Schema | Role / Warehouse | Actions Performed |
| :--- | :--- | :--- | :--- | :--- |
| **CI (`dbt-ci-test`)** | `pull_request` → `main` | `DBT_CI_PR_<PR#>` | `dbt_role` / `dbt_wh` | `dbt deps` + `dbt build --target ci` (validates models & tests before merge) |
| **CD (`dbt-cd-deploy`)** | `push` → `main` | `DBT_SCHEMA` (Prod) | `dbt_role` / `dbt_wh` | `dbt deps` + `dbt run --target prod` + `dbt test --target prod` |

### Required GitHub Secrets
Configured under **Settings → Secrets and variables → Actions**:
- `SNOWFLAKE_ACCOUNT` — Snowflake Account Identifier
- `SNOWFLAKE_USER` — Snowflake Login Name
- `SNOWFLAKE_PASSWORD` — Snowflake Password

---

## Power BI Dashboard (Hybrid Executive + Analytical)

- **Live Interactive Report:** [View Sales & Orders Dashboard on Power BI Service](https://app.fabric.microsoft.com/view?r=eyJrIjoiMjJmZTcxZjEtMzY5NS00MGY4LWFmMWQtNTQ4MDg2Mzc5MjM4IiwidCI6IjM3MGZiM2I4LTMzMDYtNDg5MC05MDYzLWNjMDhiZTc4ODI1NyIsImMiOjEwfQ%3D%3D)
- **Template File (`.pbit`):** [`powerbi/sales_orders_dashboard.pbit`](powerbi/sales_orders_dashboard.pbit)
- **Snowflake BI Views Script:** [`powerbi/create_pbi_views.sql`](powerbi/create_pbi_views.sql)

### Dashboard Design & Star Schema
Built on a single-direction **Star Schema** (`VW_PBI_DATE` 1→\* `VW_PBI_ORDERS` 1→\* `VW_PBI_ORDER_ITEMS`) with 19 DAX measures:

1. **Page 1 — Executive Sales & Order Overview (`VW_PBI_ORDERS`):** Tracks macro KPIs (`Total Revenue`, `Gross Item Sales`, `Total Discount`, `Discount Rate %`, `Total Orders`, `AOV`), quarterly Revenue & Orders trend, Order Status distribution (`F`, `O`, `P`), Top 8 Customers, and Repeat Customer Rate.
2. **Page 2 — Product & Discount Deep-Dive (`VW_PBI_ORDER_ITEMS`):** Enables analytical drill-down by `PART_KEY` with Top 10 Products, a 3-variable Scatter Plot (`Line Items` vs `Extended Price` vs `Total Discount`), and an order line-item detail table.

---

## Pipeline Observability (Grafana + Prometheus + StatsD)

Real-time pipeline telemetry is exported from **Apache Airflow** via **StatsD**, scraped by **Prometheus**, and visualized in a pre-provisioned **Grafana** dashboard scoped specifically to `dbt_dag` ([`monitoring/dashboards/dbt_airflow_snowflake_dashboard.json`](monitoring/dashboards/dbt_airflow_snowflake_dashboard.json)).

![Grafana Observability Dashboard](assets/grafana_observability_dashboard.png)

### Tracked Metrics
1. **Pipeline Health KPIs:** Task Success Rate (`%`), Failed dbt Tasks, Completed dbt Models/Tests, Succeeded DAG Runs, and live Airflow Scheduler Heartbeat status.
2. **Model-Level Execution Performance:** End-to-End `dbt_dag` Run Duration (`Avg` & `p90`) and per-model/test execution times on Snowflake (`stg_tpch_orders`, `stg_tpch_line_items`, `int_order_items`, `fct_orders`).
3. **System & Resource Health:** Task Queue Latency (`ms`), Completed Runs per dbt Model/Test, and Airflow Pool/Executor Slot capacity.
4. **Snowflake Cost & Query Ready:** Pre-installs the official `grafana-snowflake-datasource` plugin for querying `SNOWFLAKE.ACCOUNT_USAGE` (`WAREHOUSE_METERING_HISTORY` & `QUERY_HISTORY`).

### Start the Monitoring Stack
```bash
cd monitoring
docker compose up -d
```
Then open Grafana at `http://localhost:3000` (auto-provisioned under **Dashboards → Data Engineering → `dbt_dag — Snowflake ETL Observability`**).

---

## Quick Start (Local Airflow + Cosmos)

### Prerequisites
- [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- [Astro CLI](https://www.astronomer.io/docs/astro/cli/install-cli)
- A [Snowflake](https://www.snowflake.com/) account with `DBT_DB.DBT_SCHEMA`, `dbt_role`, and `dbt_wh`

### 1. Clone the repository
```bash
git clone https://github.com/tuandnguyen99/dbt-airflow-snowflake-etl.git
cd dbt-airflow-snowflake-etl
```

### 2. Start Airflow locally
```bash
astro dev start
```
Once running, open the Airflow UI URL printed by Astro CLI (e.g., `http://localhost:8080`).

### 3. Configure Snowflake Connection
In the Airflow UI, go to **Admin → Connections → + (Add)** and create a connection with:
- **Connection Id:** `snowflake_conn`
- **Connection Type:** `Snowflake`
- **Login / Password / Account / Warehouse / Role:** Your Snowflake credentials
- **Schema:** `dbt_schema`
- **Database:** `dbt_db`

### 4. Run the Pipeline
Enable and trigger **`dbt_dag`** in the Airflow UI. Astronomer Cosmos automatically parses the dbt project and renders each dbt model and test as an individual Airflow task.

### 5. Airflow Cosmos Demo
![Airflow Cosmos DAG Demo](assets/airflow_cosmos_demo.png)

---

## Key Highlights

- **Automated CI/CD with Least-Privilege RBAC:** GitHub Actions validates every Pull Request in an isolated Snowflake CI schema and deploys to Production using `dbt_role` (avoiding `ACCOUNTADMIN`) with encrypted GitHub Secrets.
- **Data Quality Guardrails:** dbt tests (`unique`, `not_null`, `accepted_values`, `relationships`) run automatically before changes reach Power BI, preserving a reliable Single Source of Truth.
- **Git-Friendly BI Delivery:** Tracks lightweight `.pbit` templates and SQL view definitions in Git (excluding heavy `.pbix` binaries via `.gitignore`), paired with a live interactive Power BI Service link.
- **Isolated dbt Environment & Model-Level Lineage:** `dbt-snowflake` runs inside a dedicated virtual environment (`dbt_venv`) in Docker, with Astronomer Cosmos exposing every dbt model and test as an individual Airflow task.
- **Production-Grade Pipeline Observability:** Zero-touch Docker Compose monitoring stack (StatsD → Prometheus → Grafana) with auto-provisioned dashboards tracking model-level Snowflake execution times, queue latency, and scheduler health.

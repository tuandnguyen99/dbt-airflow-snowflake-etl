# ELT Pipeline: dbt + Apache Airflow (Cosmos) + Snowflake

An end-to-end modern ELT data pipeline orchestrated with **Apache Airflow** and **Astronomer Cosmos**, transforming raw data in **Snowflake** using **dbt (data build tool)**.

---

## Architecture

```text
Snowflake (Raw Data)
        │
        ▼
  dbt Transformations (Staging → Marts + Data Quality Tests)
        │
        ▼
Apache Airflow + Astronomer Cosmos (Automated Daily Orchestration in Docker)
```

---

## Tech Stack

- **Data Warehouse:** Snowflake
- **Transformation & Testing:** dbt (`dbt-snowflake`)
- **Orchestration:** Apache Airflow & Astronomer Cosmos (`DbtDag`)
- **Containerization:** Docker & Astro CLI

---

## Project Structure

```text
dbt-airflow-snowflake-etl/
├── dags/
│   ├── dbt/
│   │   └── data_pipeline_project/   # dbt project (models, macros, tests, dbt_project.yml)
│   └── dbt_dag.py                   # Cosmos DbtDag orchestrating dbt models in Airflow
├── Dockerfile                       # Sets up isolated dbt virtual environment (dbt_venv)
├── requirements.txt                 # Astronomer Cosmos & Snowflake Airflow provider
└── README.md
```

---

## Quick Start

### Prerequisites
- [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- [Astro CLI](https://www.astronomer.io/docs/astro/cli/install-cli)
- A [Snowflake](https://www.snowflake.com/) account with a database (`dbt_db`) and schema (`dbt_schema`)

### 1. Clone the repository
```bash
git clone https://github.com/tuandnguyen99/dbt-airflow-snowflake-etl.git
cd dbt-airflow-snowflake-etl
```

### 2. Start Airflow locally
```bash
astro dev start
```
Once running, open the Airflow UI at `http://localhost:8080`.

### 3. Configure Snowflake Connection
In the Airflow UI, go to **Admin → Connections → + (Add)** and create a connection with:
- **Connection Id:** `snowflake_conn`
- **Connection Type:** `Snowflake`
- **Login / Password / Account / Warehouse / Role:** Your Snowflake credentials
- **Schema:** `dbt_schema`
- **Database:** `dbt_db`

### 4. Run the Pipeline
Enable and trigger **`dbt_dag`** in the Airflow UI. Astronomer Cosmos automatically parses the dbt project and renders each dbt model and test as an individual Airflow task.

### 5. Demo
<img width="926" height="529" alt="image" src="https://github.com/user-attachments/assets/789b4d8d-2983-4bae-8403-0519ff79b8e2" />

---

## Key Highlights

- **Isolated dbt environment:** `dbt-snowflake` runs inside a dedicated virtual environment (`dbt_venv`) defined in the `Dockerfile` to avoid dependency conflicts with Airflow.
- **Model-level visibility:** Using Astronomer Cosmos, every dbt model and test is exposed as a native Airflow task with full lineage, retry, and logging support.

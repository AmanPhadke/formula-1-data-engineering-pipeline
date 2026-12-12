<img width="1536" height="1024" alt="Formula 1 Data Engineering Journey" src="https://github.com/user-attachments/assets/db001e1f-2422-4c6f-8b51-3cb21822f30f" /><img width="1536" height="1024" alt="Formula 1 Data Engineering Journey" src="https://github.com/user-attachments/assets/ec518276-907c-46e0-b546-9e99517e0c6d" /># Formula 1 Data Engineering Pipeline

<img width="1774" height="887" alt="F1 Data Engineering Pipeline" src="https://github.com/user-attachments/assets/4aee1b16-51ed-465e-af3a-65b498111b06" />

An end-to-end ELT pipeline that takes raw Formula 1 data from Kaggle, lands it in Google Cloud Storage, loads it into Snowflake, and transforms it with dbt through a **bronze → silver → gold** medallion architecture. The gold layer exposes a **star schema** and a **One Big Table (OBT)** for analytics.

---

## Tech Stack

| Layer | Tool |
|---|---|
| Source data | Kaggle (Formula 1 dataset) |
| Object storage | Google Cloud Storage (GCS) |
| Data warehouse | Snowflake |
| Transformation | dbt (`dbt-snowflake` adapter) + Jinja |
| Version control | Git / GitHub |

---

<img width="1774" height="887" alt="Formula 1 Data Pipeline Flowchart" src="https://github.com/user-attachments/assets/14327e65-35e8-4b9a-9053-92f61c0292cf" />

## Architecture

```mermaid
flowchart LR
    A[Kaggle CSVs<br/>drivers, races,<br/>results, lap_times] --> B[GCS Bucket]
    B -->|Storage integration<br/>+ COPY INTO| C[(Snowflake<br/>STAGING schema)]
    C -->|dbt incremental| D[BRONZE]
    D -->|cleaning macros| E[SILVER]
    E --> F[GOLD<br/>Star schema + OBT]
```

### Data volumes

| Table | Rows |
|---|---|
| drivers | 861 |
| races | 1,125 |
| results | 26,759 |
| lap_times | 589,081 |

---

## Pipeline Walkthrough

### 1. Extract and load
1. Downloaded the `drivers`, `races`, `results` and `lap_times` files from Kaggle.
2. Stored the files in a Google Cloud Storage bucket.
3. Created a new Snowflake database and connected the GCS bucket to Snowflake to ingest the data.
4. Loaded the raw data into the **staging** schema.

### 2. Transform with dbt
5. Set up a dbt project using Snowflake as the adapter, so dbt reads from and writes to the warehouse directly.
6. Applied dbt concepts: materializations, materialization configs and lineage.
7. Wrote a custom `generate_schema_name` macro so models land in clean schemas (`bronze`, `silver`, `gold`) without dbt's default prefix.

### 3. Layers

| Layer | Purpose | Materialization |
|---|---|---|
| **Bronze** | Staging data moved into dbt, loaded incrementally | Incremental |
| **Silver** | Cleaned and standardized data, with derived columns | Incremental |
| **Gold** | Star schema (dimensions and facts) plus the OBT | Table / ephemeral / snapshot |

---

## Key Design Decisions

### Incremental loading with `_loaded_at`
The raw files had no timestamp column, so incremental loading wasn't possible at first. I rebuilt the DDL for the staging tables to add a `_loaded_at` column defaulting to `CURRENT_TIMESTAMP`, reloaded the data, and used that column to drive incremental models in the bronze layer through dbt's incremental materialization and Jinja (`is_incremental()`).

### Macros
Reusable Jinja macros keep the transformation logic in one place:

| Macro | What it does |
|---|---|
| `generate_schema_name` | Uses the custom schema name only, with no default prefix |
| `finish_podium` | Converts `positionorder` into a finishing tier: `WIN`, `PODIUM`, `TOP10`, `OUTSIDE` |
| `driver_age` | Derives driver age from date of birth |
| `trim_upper` | Standard text cleaning (trim and uppercase) |

### Metadata-driven pipeline
The OBT is built from a Jinja configuration list that defines each table, its alias, its columns and its join condition. Adding a table or changing a join means editing the config, not rewriting the SQL.

### Seed for a dimension
`seed_finish_category` is a dbt seed holding the finishing-tier lookup (1 = WIN, 2 = PODIUM, 3 = TOP10, 4 = OUTSIDE), so labels and ordering live in one place.

### Ephemeral models
`ep_drivers` and `ep_races` are ephemeral models. They exist only as CTEs at compile time and are referenced when building the dimensions and facts, so they add no extra tables to the warehouse.

### Snapshots (SCD Type 2)
Driver and race dimensions are tracked with dbt snapshots using the `check` strategy, since the source has no reliable update timestamp. A new version row is created whenever a tracked attribute changes.

---

## Gold Layer

The gold layer holds both a star schema and an OBT.

**Dimensions**
- `dim_drivers` (snapshot): driver attributes such as name, nationality and date of birth
- `dim_races` (snapshot): race name, date, season, round and circuit
- `seed_finish_category`: finishing-tier lookup

**Facts**
- Results fact: one row per driver per race
- Lap-times fact: one row per driver per lap

**OBT**
A wide, denormalized table joining the facts and dimensions, intended for dashboards and ad hoc analysis without writing joins.

> **Grain note:** results and lap times have different grains, so they are kept as separate facts. Joining race-level values onto lap-level rows repeats them on every lap, which breaks aggregations such as `SUM(points)`.

---

## Project Structure

```
fq_project/
├── analyses/
├── macros/
│   ├── driver_age.sql
│   ├── finish_podium.sql
│   ├── generate_schema_name.sql
│   └── trim_upper.sql
├── models/
│   ├── sources/        # source definitions
│   ├── bronze/         # incremental loads from staging
│   ├── silver/         # cleaned and transformed data
│   └── gold/
│       ├── ephemeral/  # ep_drivers, ep_races
│       ├── fact.sql
│       └── obt.sql
├── seeds/
│   └── seed_finish_category.csv
├── snapshots/
│   ├── dim_drivers.yml
│   └── dim_races.yml
├── tests/
│   └── source_tests.sql
└── dbt_project.yml
```

---

## Getting Started

### Prerequisites
- Python 3.9+
- A Snowflake account with a warehouse, database and role
- The Formula 1 CSVs already loaded into the Snowflake staging schema

### Setup

```bash
# clone the repo
git clone https://github.com/AmanPhadke/<repo-name>.git
cd <repo-name>/fq_project

# create an environment and install dbt
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install dbt-snowflake
```

### Configure the connection
Create `~/.dbt/profiles.yml` with your own credentials. **Never commit this file.**

```yaml
fq_project:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: <your_account>
      user: <your_user>
      password: <your_password>
      role: <your_role>
      database: FORMULA
      warehouse: <your_warehouse>
      schema: <default_schema>
      threads: 1
```

### Run the pipeline

```bash
dbt debug                # verify the connection
dbt seed                 # load seed_finish_category
dbt run                  # build bronze, silver and gold models
dbt snapshot             # build SCD2 dimension snapshots
dbt test                 # run data tests
```

Or run everything in dependency order:

```bash
dbt build
```

---

## What I Learned

- Designing a medallion architecture (bronze, silver, gold) in dbt
- Incremental models, and why `unique_key` must match the table's real grain (a non-unique key makes the MERGE explode)
- Writing reusable Jinja macros and metadata-driven SQL
- Dimensional modeling: choosing a grain, separating facts from dimensions, and avoiding fan-out joins
- SCD Type 2 with dbt snapshots using the `check` strategy
- Ephemeral models, seeds and custom schema naming
- Source-of-truth lineage: dimensions should come from silver, and the OBT should be the last layer

---

## Possible Improvements

- Add `unique`, `not_null` and `relationships` tests across all silver and gold models
- Add `circuits` and `constructors` dimensions
- Schedule the pipeline with an orchestrator (e.g. Airflow, dbt Cloud)
- Add a BI dashboard on top of the OBT

---

## Author

**Aman Phadke**
GitHub: [AmanPhadke](https://github.com/AmanPhadke)

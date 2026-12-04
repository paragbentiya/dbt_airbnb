# dbt_airbnb

End-to-end Airbnb analytics engineering project built with **dbt Core** and **Snowflake**. It transforms raw Airbnb listings, hosts, and reviews data into cleansed dimension tables, incremental fact tables, SCD Type 2 snapshots, and analytical marts with automated data quality tests and documentation.

---

## Architecture & Data Model

### Input Schema

![Input Schema](assets/input_schema.png)

### Transformation Layers

| Layer | Folder | Materialization | Description |
| :--- | :--- | :--- | :--- |
| **Sources** | `models/sources.yml` | Raw tables (`AIRBNB.RAW`) | Raw `raw_listings`, `raw_hosts`, and `raw_reviews` (with freshness monitoring on `reviews`). |
| **Staging (`src`)** | `models/src/` | Ephemeral | Lightweight column aliasing and standardization (`src_hosts`, `src_listings`, `src_reviews`). |
| **Dimensions (`dim`)** | `models/dim/` | Tables & Versioned Views | Cleansed entities (`dim_hosts_cleansed` v1/v2 with enforced contract, `dim_listings_cleansed`, `dim_listings_w_hosts`, `dim_long_term_listings`). |
| **Facts (`fct`)** | `models/fct/` | Incremental | `fct_reviews` with surrogate key (`review_id`) and optional `start_date`/`end_date` backfill variables. |
| **Marts (`mart`)** | `models/mart/` | Incremental (Microbatch) | `mart_fullmoon_reviews` enriches reviews with a `full moon` / `not full moon` flag based on `seed_full_moon_dates`. |
| **Snapshots** | `snapshots/` | SCD Type 2 | `scd_raw_hosts` and `scd_raw_listings` track historical changes using `updated_at` and invalidate hard deletes. |
| **Seeds** | `seeds/` | Table | `seed_full_moon_dates.csv` reference dates used by `mart_fullmoon_reviews`. |

### Auditing, Testing & Governance

- **Run Audit Logging** (`dbt_project.yml`): Creates `<target.schema>.audit_log` on run start and inserts model execution timestamps via a `+post-hook`.
- **Data Quality Tests**:
  - Schema tests (`unique`, `not_null`, `relationships`, `accepted_values`) and `dbt_expectations` checks in `models/schema.yml` and `models/sources.yml`.
  - Custom generic tests (`tests/generic/minimum_row_count.sql`, `tests/generic/positive_values.sql`) and singular tests (`tests/consistent_created_at.sql`, `tests/dim_listings_minimum_nights.sql`).
  - Test failures are persisted in `<target.schema>_test_failures` (`+store_failures: true`).
  - Unit test for `mart_fullmoon_reviews` defined in `models/mart/unit_test.yml`.
- **Exposures & Selectors**:
  - `executive_dashboard` exposure (`models/dashboards.yml`) linking Preset/Superset downstream reporting to `dim_listings_w_hosts` and `mart_fullmoon_reviews`.
  - `dim_except_listings_w_hosts` selector (`selectors.yml`).

---

## Tech Stack

- **Python**: `>=3.10, <3.14` (`pyproject.toml`)
- **dbt**: `dbt-core ~=1.11.0`, `dbt-snowflake ~=1.11.0`, `dbt-autofix ~=0.18.0`
- **dbt Packages** (`packages.yml`): `dbt-labs/dbt_utils` (`1.3.3`), `metaplane/dbt_expectations` (`0.10.10`)
- **Orchestration**: `dagster-dbt ~=0.28.0`, `dagster-webserver ~=1.12.0`
- **Warehouse**: Snowflake (key-pair authentication via `_prod_profiles/profiles.yml`)

---

## Project Structure

```text
dbt_airbnb/
├── _prod_profiles/
│   └── profiles.yml                 # Snowflake key-pair profiles (dev, staging, prod)
├── assets/
│   └── input_schema.png             # Raw Airbnb entity-relationship diagram
├── macros/
│   ├── no_empty_strings.sql         # Generates non-null / non-empty checks for string columns
│   ├── select_positive_values.sql   # Reusable filter macro for positive column values
│   └── variables.sql                # Demo macro illustrating Jinja & dbt vars
├── models/
│   ├── dim/                         # Dimension models (hosts, listings, listings+hosts, long-term)
│   ├── fct/                         # Incremental fact models (fct_reviews)
│   ├── mart/                        # Analytical marts & unit tests (mart_fullmoon_reviews)
│   ├── src/                         # Ephemeral staging models over raw sources
│   ├── dashboards.yml               # Downstream BI exposure definitions
│   ├── docs.md                      # Reusable dbt docs blocks
│   ├── overview.md                  # Landing page for dbt docs site
│   ├── schema.yml                   # Model contracts, versions, and tests
│   ├── sources.yml                  # Raw Snowflake source definitions & freshness
│   └── test_docs.yml                # Documentation for custom generic tests
├── seeds/
│   └── seed_full_moon_dates.csv     # Full moon reference dates
├── snapshots/
│   ├── raw_hosts_snapshot.yml       # SCD Type 2 snapshot on raw_hosts
│   └── raw_listings_snapshot.yml    # SCD Type 2 snapshot on raw_listings
├── tests/
│   ├── generic/                     # Reusable generic test definitions
│   ├── consistent_created_at.sql    # Ensures review dates are not earlier than listing creation
│   └── dim_listings_minimum_nights.sql
├── dbt_project.yml                  # Core dbt project configuration & hooks
├── packages.yml                     # dbt package dependencies
├── pyproject.toml                   # Python dependencies
└── selectors.yml                    # Custom node selection rules
```

---

## Getting Started

### 1. Install Dependencies

```bash
pip install -e .
dbt deps
```

### 2. Configure Environment Variables

`_prod_profiles/profiles.yml` uses Snowflake key-pair authentication via environment variables:

```bash
export SNOWFLAKE_ACCOUNT="<account_identifier>"
export DBT_USER="<snowflake_username>"
export PRIVATE_KEY="<private_key_pem>"
export PRIVATE_KEY_PASSPHRASE="<passphrase>"
export DBT_ENV_NAME="dev"   # Used to build schema DBT_<DBT_ENV_NAME> on target=dev
```

*(Note: Snowpark Python models such as `dim_long_term_listings.py` require Snowflake third-party Python/Anaconda packages to be enabled on your account.)*

### 3. Run the Pipeline

```bash
dbt seed
dbt snapshot
dbt run --profiles-dir _prod_profiles
dbt test --profiles-dir _prod_profiles
```

To backfill `fct_reviews` for a specific date window:

```bash
dbt run --select fct_reviews --vars '{"start_date": "2024-01-01", "end_date": "2024-02-01"}'
```

### 4. Generate Documentation

```bash
dbt docs generate --profiles-dir _prod_profiles
dbt docs serve --profiles-dir _prod_profiles
```

---

## License

Licensed under **Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International (CC BY-NC-SA 4.0)** — see [LICENSE.md](LICENSE.md).

# Airbnb dbt Project

## Overview

This project is a dbt analytics pipeline for Airbnb data. Raw Airbnb files are loaded from AWS S3 into Snowflake, then transformed through Bronze, Silver, and Gold layers using dbt. The final output is a star schema built with fact and dimension tables.

Key points:
- Source data fetched from `S3`
- Raw landing layer in Snowflake Bronze
- dbt transformation layers: Bronze → Silver → Gold
- Metadata-driven pipeline using Jinja macros
- Final fact and dimension models for analytics

## Architecture

### Layers

- `Bronze`: raw Snowflake landing tables from S3
- `Silver`: cleaned, standardized, enriched datasets
- `Gold`: business-ready fact and dimension tables

### Pipeline flow

```mermaid
flowchart LR
    A["📦 AWS S3"]
    B["❄️ Snowflake Bronze"]
    C["🟦 dbt Silver"]
    D["🟩 dbt Gold"]
    E["📊 Fact / Dimension schema"]

    A --> B
    B --> C
    C --> D
    D --> E
```

### Detailed transformation flow

```mermaid
flowchart TD
    subgraph ingest [Data ingestion]
        raw[(S3 raw files)]
        bronze[(Snowflake Bronze tables)]
    end

    subgraph transform [dbt transformation]
        meta[(Metadata definitions)]
        silver[(Silver cleaned models)]
        gold[(Gold marts)]
    end

    subgraph analytics [Analytics schema]
        dim[(Dimension tables)]
        fact[(Fact tables)]
    end

    raw --> bronze
    bronze --> silver
    meta --> silver
    silver --> gold
    gold --> dim
    gold --> fact
```

## Project structure

- `models/`
  - `staging/`: Bronze / raw staging models
  - `silver/`: Silver layer models
  - `gold/`: Gold layer models
- `macros/`: reusable dbt macros and metadata-driven logic
- `seeds/`: reference and lookup data
- `snapshots/`: optional historical snapshots
- `tests/`: dbt schema and data tests
- `analysis/`: ad hoc analysis queries

## Data ingestion

1. Raw Airbnb files are stored in AWS S3.
2. Snowflake external stage or Snowpipe reads S3 files.
3. `COPY INTO` or Snowflake load process writes raw data to Bronze tables.
4. Bronze tables remain as a landing layer for traceability.
5. dbt consumes Bronze tables for downstream Silver and Gold transformations.

## Bronze / Silver / Gold layers

### Bronze

- Raw data loaded from S3 into Snowflake.
- Minimal transformation.
- Preserve original schema and values.
- Keep Bronze tables as exact landing layer.

### Silver

- Clean and standardize data.
- Rename columns, apply data type casts, normalize values.
- Deduplicate records.
- Enrich data with computed fields and lookup values.
- Use Jinja macros for repeated transformations.
- Leverage metadata definitions for consistent processing.

### Gold

- Create analytics-ready fact and dimension tables.
- Apply business logic and aggregations.
- Build star schema for reporting and BI.
- Typical Gold models:
  - `fact_bookings`
  - `dim_listings`
  - `dim_hosts`
  - `dim_dates`
  - `dim_locations`

## Metadata-driven pipeline

This project uses metadata to drive model generation and transformation rules.

Typical pattern:
- Model metadata defined in `schema.yml`, `config.yml`, or metadata files.
- Macros read metadata to build column lists, tests, and model configs.
- Jinja templates apply common transformations consistently.
- Metadata drives:
  - column selection
  - data type casting
  - null handling
  - descriptions and documentation
  - automated tests

## Jinja usage

Common Jinja patterns in this project:
- `{{ config(materialized='table') }}`
- `{{ dbt_utils.star(from=ref('stg_listings'), except=['bad_col']) }}`
- `{{ metadata_column_list('listing') }}`
- `{{ clean_text(column) }}`

Jinja macros help keep transformation logic reusable and metadata-driven.

## Setup

### Requirements

- Python 3.10+
- dbt Core 1.5+ (or the version configured for this project)
- `dbt-snowflake` adapter
- Snowflake account and warehouse
- AWS S3 access
- `profiles.yml` configured

### Install dependencies

```bash
git clone https://github.com/nareshAiNexus/airbnb_data_pipeline.git
cd d:\dbt_project\airbnb
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
```

If `requirements.txt` is not available:

```bash
pip install dbt-core dbt-snowflake
```

### Configure `profiles.yml`

Example Snowflake profile:

```yaml
airbnb:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: your_account
      user: your_user
      password: your_password
      role: SYSADMIN
      database: AIRBNB_DB
      warehouse: AIRBNB_WH
      schema: BRONZE
      threads: 4
      client_session_keep_alive: False
```

## Running the project

### Validate connection

```bash
dbt debug
```

### Run all models

```bash
dbt run
```

### Run specific layers

```bash
dbt run --select bronze+
dbt run --select silver+
dbt run --select gold+
```

### Run a single model

```bash
dbt run --select <model_name>
```

## Testing

### Run all dbt tests

```bash
dbt test
```

### Run schema tests only

```bash
dbt test --select schema
```

### Run data tests only

```bash
dbt test --select data
```

## Documentation

Generate and serve docs:

```bash
dbt docs generate
dbt docs serve
```

This creates model documentation and lineage graphs for the Bronze → Silver → Gold pipeline.

## Recommended workflow

1. `dbt debug`
2. `dbt deps`
3. `dbt seed`
4. `dbt run --select bronze+`
5. `dbt run --select silver+`
6. `dbt run --select gold+`
7. `dbt test`
8. `dbt docs generate`

## Notes

- Keep Snowflake Bronze tables aligned with S3 raw source schemas.
- Use metadata-driven macros for maintainability.
- Document every model in `schema.yml` files.
- Build the final star schema in Gold for analytics and reporting.
- Validate new sources through the Bronze → Silver → Gold flow.

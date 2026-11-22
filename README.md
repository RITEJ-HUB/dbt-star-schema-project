# dbt-star-schema-project

Kimball star schema with dbt-core, SCD Type 2, dbt tests and AI documentation helper.

## Project Overview

This project implements a data warehouse based on the **Kimball star schema methodology**, using dbt Core and PostgreSQL. It uses the Superstore dataset to transform raw data into structured models suitable for analytical reporting.

## Technologies

- **dbt Core** — data transformation and orchestration
- **PostgreSQL** — data warehouse database
- **SQL** — data cleaning and transformation
- **Git and GitHub** — version control and collaboration

## Data Pipeline

The pipeline follows these main steps:

1. **Data loading:** load the Superstore CSV dataset using a dbt seed.
2. **Staging:** clean and standardize the source data.
3. **Dimensional modeling:** build dimension tables and a sales fact table.
4. **Data quality:** validate the models using dbt tests.
5. **Historical tracking:** use a snapshot to track customer changes with SCD Type 2.
6. **Analysis:** provide SQL analyses for sales, products, discounts and shipping delays.

## Data Models

The project includes:

- `stg_superstore` — cleaned Superstore data
- `dim_date` — date dimension
- `dim_geography` — geographic dimension
- `dim_product` — product dimension
- `dim_ship_mode` — shipping mode dimension
- `dim_customer` — customer dimension
- `fct_sales` — sales fact table
- `customers_snapshot` — historical tracking of customer changes

## Data Quality

The project includes tests for:

- Unique and non-null keys
- Accepted values for categorical columns
- Valid discounts and quantities
- Shipping dates after order dates
- Referential integrity between fact and dimension tables
- Reconciliation between staging data and the fact table

## How to Run

Activate your Python virtual environment and configure the PostgreSQL connection in your dbt profile.

Run the following commands from the project directory:

```bash
dbt debug
dbt seed
dbt build
dbt docs generate
```

To open the generated documentation locally:

```bash
dbt docs serve
```

## SQL Analyses

The project includes four SQL analyses:

- Profit and sales by region
- Top 10 products by units sold
- Impact of discounts on sales and profit
- Average shipping delay by shipping mode

## Test Results

The latest successful build completed with:

- 51 successful operations
- 0 warnings
- 0 errors

## Repository Structure

```text
models/
  staging/
  marts/
snapshots/
analyses/
seeds/
tests/
docs/
```

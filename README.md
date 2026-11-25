
# dbt-star-schema-project

Kimball star schema with dbt-core, SCD Type 2, dbt tests and an AI documentation helper.

**Course:** AI Engineering & Software Architecture, 3BI / 3BIS (2026-2027), ISG Tunis
**Project 30 | GenBI:** Dimensional Data Warehouse Modeling & Kimball Star-Schema Engineering with dbt-core

**Team:** Ritej Benissa, Eya Ben Ayed, Amina Ben Amor, Emna Ghannem

---

## 1. Overview

This project turns the raw Superstore sales dataset (9,994 order lines) into a tested and documented dimensional data warehouse in PostgreSQL, using an ELT approach with dbt.

- Load the CSV into PostgreSQL as a dbt seed
- Clean and standardize it in a staging layer
- Build reusable dimensions and a central sales fact table
- Track customer segment changes with an SCD Type 2 snapshot
- Validate the data with automated tests
- Generate lineage documentation and AI-assisted column descriptions

## 2. Tech stack

| Tool | Role |
|---|---|
| dbt-core + dbt-postgres | SQL transformations, dependencies, tests, documentation |
| PostgreSQL | Storage of raw and transformed data |
| Python | AI documentation helper |
| Git / GitHub | Version control and collaboration (branches + pull requests) |

The project runs locally on Windows with PowerShell.

## 3. Architecture

```
raw_superstore (seed)
        |
stg_superstore (view)
        |-- int_customers_base (view) --> customers_snapshot (SCD2) --> dim_customer
        |-- dim_date
        |-- dim_geography
        |-- dim_product
        |-- dim_ship_mode
        `-- fct_sales (incremental)
```

| Layer | Objects | Materialization |
|---|---|---|
| Seed | `raw_superstore` | seed |
| Staging | `stg_superstore` | view |
| Intermediate | `int_customers_base` | view |
| Snapshot | `customers_snapshot` | snapshot (SCD Type 2) |
| Marts | `dim_customer`, `dim_date`, `dim_geography`, `dim_product`, `dim_ship_mode`, `fct_sales` | tables, `fct_sales` incremental |

### Star schema design

1. **Process:** sales order fulfillment
2. **Grain:** one row per order line (`row_id`)
3. **Dimensions:** customer, product, geography, ship mode, date (used twice: order date and ship date)
4. **Measures:** `sales`, `quantity`, `profit` (additive); `discount` (rate, non-additive)

### Row counts (last successful build)

| Table | Rows |
|---|---|
| raw_superstore | 9,994 |
| fct_sales | 9,994 |
| dim_customer | 793 |
| dim_product | 1,894 |
| dim_geography | 632 |
| dim_date | 1,464 |
| dim_ship_mode | 4 |

### Key design decisions

- **Surrogate keys** are md5 hashes, for example `md5(product_id || product_name)`, because 32 product IDs carry two different names.
- **SCD Type 2 tracks `segment` only.** City belongs to geography, not to the customer.
- **Staging** trims stray spaces, converts text dates to real dates, pads postal codes, and removes non-breaking spaces.
- **`fct_sales` is incremental** on `row_id`. Known limit: a corrected old row is missed, so use `dbt run --full-refresh` in that case.
- `raw_superstore` is read through `ref()` (it is a seed, not a declared source).

## 4. Data quality

- **Generic tests:** `not_null`, `unique`, `relationships`, `accepted_values`
- **5 singular SQL tests** in `tests/`:

| Test | Checks |
|---|---|
| `assert_discount_between_0_and_1` | discount is between 0 and 1 |
| `assert_quantity_positive` | quantity is greater than 0 |
| `assert_ship_date_after_order_date` | shipping does not precede the order |
| `assert_fact_reconciles_with_staging` | fact row count and sales total match staging |
| `assert_one_current_version_per_customer` | exactly one current SCD2 row per customer |

Last full run: `PASS=51 WARN=0 ERROR=0 SKIP=0`.

## 5. Documentation and lineage

```powershell
dbt docs generate
dbt docs serve --port 8081
```

Open http://localhost:8081 and click the lineage graph icon. Useful selectors:

| `--select` | `--exclude` | Shows |
|---|---|---|
| `raw_superstore+` | `resource_type:test` | full data flow |
| `+dim_customer` | `resource_type:test` | SCD2 path |
| `stg_superstore+` | `resource_type:test` | impact analysis |

## 6. AI documentation helper

`ai_helper/ai_doc_helper.py` reads `target/manifest.json` and `target/catalog.json` and writes:

- `docs/ai_generated/generated_docs.md`
- `docs/ai_generated/generated_descriptions.yml`

Two modes:

- **Template mode:** builds descriptions from verified metadata. This is the mode used in the pipeline.
- **LLM mode:** implemented with the Anthropic API but not executed, because it requires a paid API key.

Main functions: `extract_facts()`, `describe_template()`, `describe_llm()`, `guard()`, `write_outputs()`.

## 7. Getting started

**Prerequisites:** Python, PostgreSQL running locally, a `profiles.yml` with your connection (not committed, it is in `.gitignore`).

```powershell
# 1. Install
pip install dbt-core dbt-postgres

# 2. Check configuration and database connection
dbt debug

# 3. Build everything (seed, models, snapshot, tests)
dbt build
```

### One-command pipeline

```powershell
.\run_pipeline.bat
```

It runs, in order: `dbt build`, `dbt docs generate`, the AI helper in template mode, then a verification gate. It stops at the first failing stage and prints `SUCCESS: gate passed, docs and AI descriptions generated.` only if every stage passes.

### Useful commands

| Command | What it does |
|---|---|
| `dbt seed` | Loads the CSV into a table |
| `dbt snapshot` | Records history of changes (SCD Type 2) |
| `dbt run` | Builds the models |
| `dbt test` | Runs the data tests |
| `dbt build` | Runs seeds, models, snapshots and tests in order |
| `dbt docs generate` | Creates documentation and `manifest.json` |
| `dbt docs serve` | Opens the docs and lineage graph |

## 8. Project structure

```
dbt-star-schema-project/
├── ai_helper/          # AI documentation helper (Python)
├── analyses/           # business queries (profit by region, top products, discount impact, ship delay)
├── docs/               # generated documentation (docs/ai_generated)
├── macros/             # Jinja macros (clean_text_cols, scd2_columns, ...)
├── models/             # staging, intermediate and marts models
├── seeds/              # raw_superstore.csv
├── snapshots/          # customers_snapshot.sql
├── tests/              # 5 singular SQL tests
├── tests_templates/    # generic test template
├── dbt_project.yml
├── run_pipeline.bat
└── README.md
```

## 9. Limitations and next steps

- LLM mode is implemented but was not run (no paid API key).
- Incremental logic on `row_id` does not capture corrections to existing rows.
- A second fact table (`fct_mrr_movements`) is designed but not built, because Superstore has no subscription data.
- Possible extensions: declare the seed as a dbt `source`, add CI/CD, schedule the pipeline.

## 10. Git workflow

Work was done on feature and fix branches and merged through pull requests into `main`.

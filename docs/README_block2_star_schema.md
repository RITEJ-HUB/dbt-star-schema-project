# Block 2: Kimball star schema (Emna Ghannem)

## What this block contains
| Folder | Content |
|---|---|
| `models/marts/` | `dim_customer`, `dim_product`, `dim_geography`, `dim_ship_mode`, `dim_date`, `fact_sales`, and `schema.yml` (descriptions and tests) |
| `tests/` | `assert_fact_reconciles_with_staging.sql`, `assert_one_current_version_per_customer.sql` |
| `analyses/` | `q1_profit_by_region`, `q2_top_products`, `q3_discount_impact`, `q4_ship_delay` |
| `docs/` | `er_diagram.mmd` (source) and `er_diagram.png` |

## Design
- **Business process:** sales order fulfillment.
- **Grain of `fact_sales`:** one row per order line (`row_id`), 9,994 rows.
- **Surrogate keys:** md5 hashes of the business key (`date_key` is the integer YYYYMMDD).
- **Degenerate dimension:** `order_id`.
- **Role-playing dimension:** `dim_date`, used as order date and ship date.
- **Measures:** `sales`, `quantity`, `profit` (additive); `discount` (rate, non-additive).
- **`dim_product`** is keyed on the pair (`product_id`, `product_name`): 32 Product IDs carry two different names in the source.
- **`dim_customer`** is built on Eya's SCD2 snapshot `customers_snapshot`, which tracks `segment`. The first version of each customer is backdated to 1900-01-01 and the current version ends at 9999-12-31. `fact_sales` joins on `valid_from <= order_date < valid_to`.
- **`fact_sales`** is an incremental model (`unique_key='row_id'`, `delete+insert`).

## Dependencies
- `ref('stg_superstore')` (Block 1) with the 21 columns agreed in the staging contract.
- `ref('customers_snapshot')` (Block 3).

## How to run
```bash
dbt seed
dbt snapshot
dbt run --select marts
dbt test
```
After rebuilding the snapshot, rebuild the fact table with `dbt run --select fact_sales --full-refresh`, because customer keys contain the snapshot timestamp.

## Verified results (sandbox, 18 Nov 2026)
- 9,994 fact rows; total sales 2,297,200.86, identical to staging.
- Dimensions: 793 customers, 1,894 products, 632 geographies, 4 ship modes, 1,464 dates.
- 28 tests passed.

## Limits stated openly
- Superstore has no customer history: the SCD2 change in the demo is simulated, and the first version is backdated.
- The incremental filter (`row_id > max(row_id)`) only adds new rows; corrections need `--full-refresh`.
- Findings on discounts are correlations, not proof of causation.
- Six rows (row_id 182, 431, 432, 1407, 1970, 1972) have NULL measures in one teammate's raw load. They are not filtered out; the reconciliation test fails until the raw table is reloaded.

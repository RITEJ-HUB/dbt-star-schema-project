# Generated column documentation

_Generated only from manifest.json facts. Review before use._

## dim_customer

| Column | Description |
|---|---|
| `customer_key` | Column of type text. Must never be empty (not_null test). Each value must appear only once (unique test). |
| `customer_id` | Column of type text. |
| `customer_name` | Column of type text. |
| `segment` | Column of type text. |
| `valid_from` | Column of type date. |
| `valid_to` | Column of type date. |
| `is_current` | Column of type boolean. |

## dim_date

| Column | Description |
|---|---|
| `date_key` | Column of type integer. Must never be empty (not_null test). Each value must appear only once (unique test). |
| `full_date` | Column of type date. |
| `year` | Column of type integer. |
| `quarter` | Column of type integer. |
| `month` | Column of type integer. |
| `month_name` | Column of type text. |
| `day` | Column of type integer. |
| `day_name` | Column of type text. |

## dim_geography

| Column | Description |
|---|---|
| `geography_key` | Column of type text. Must never be empty (not_null test). Each value must appear only once (unique test). |
| `country` | Column of type text. |
| `state` | Column of type text. |
| `city` | Column of type text. |
| `postal_code` | Column of type text. |
| `region` | Column of type text. |

## dim_product

| Column | Description |
|---|---|
| `product_key` | Column of type text. Must never be empty (not_null test). Each value must appear only once (unique test). |
| `product_id` | Column of type text. |
| `product_name` | Column of type text. |
| `category` | Column of type text. |
| `sub_category` | Column of type text. |

## dim_ship_mode

| Column | Description |
|---|---|
| `ship_mode_key` | Column of type text. Must never be empty (not_null test). Each value must appear only once (unique test). |
| `ship_mode` | Column of type text. |

## fact_sales

| Column | Description |
|---|---|
| `row_id` | Column of type integer. Must never be empty (not_null test). Each value must appear only once (unique test). |
| `order_id` | Column of type text. Must never be empty (not_null test). |
| `customer_key` | Column of type text. Must never be empty (not_null test). Every value must exist in `dim_customer`.`customer_key` (relationships test). |
| `product_key` | Column of type text. Must never be empty (not_null test). Every value must exist in `dim_product`.`product_key` (relationships test). |
| `geography_key` | Column of type text. Must never be empty (not_null test). Every value must exist in `dim_geography`.`geography_key` (relationships test). |
| `ship_mode_key` | Column of type text. Must never be empty (not_null test). Every value must exist in `dim_ship_mode`.`ship_mode_key` (relationships test). |
| `order_date_key` | Column of type integer. Must never be empty (not_null test). Every value must exist in `dim_date`.`date_key` (relationships test). |
| `ship_date_key` | Column of type integer. Must never be empty (not_null test). Every value must exist in `dim_date`.`date_key` (relationships test). |
| `sales` | Column of type double precision. Must never be empty (not_null test). |
| `quantity` | Column of type integer. |
| `discount` | Column of type double precision. |
| `profit` | Column of type double precision. |

## data_quality_superstore

| Column | Description |
|---|---|
| `total_lignes` | Column of type bigint. |
| `sales_nulles` | Column of type bigint. |
| `quantites_nulles` | Column of type bigint. |
| `remises_nulles` | Column of type bigint. |
| `profits_nuls` | Column of type bigint. |
| `lignes_incompletes` | Column of type bigint. |

## raw_superstore

| Column | Description |
|---|---|
| `Row ID` | Column of type integer. |
| `Order ID` | Column of type text. |
| `Order Date` | Column of type text. |
| `Ship Date` | Column of type text. |
| `Ship Mode` | Column of type text. |
| `Customer ID` | Column of type text. |
| `Customer Name` | Column of type text. |
| `Segment` | Column of type text. |
| `Country` | Column of type text. |
| `City` | Column of type text. |
| `State` | Column of type text. |
| `Postal Code` | Column of type integer. |
| `Region` | Column of type text. |
| `Product ID` | Column of type text. |
| `Category` | Column of type text. |
| `Sub-Category` | Column of type text. |
| `Product Name` | Column of type text. |
| `Sales` | Column of type double precision. |
| `Quantity` | Column of type integer. |
| `Discount` | Column of type double precision. |
| `Profit` | Column of type double precision. |

## dim_customers

| Column | Description |
|---|---|
| `customer_key` | Column of type text. |
| `valid_from` | Column of type timestamp without time zone. |
| `valid_to` | Column of type timestamp without time zone. |
| `is_current` | Column of type boolean. |
| `customer_id` | Column of type text. |
| `customer_name` | Column of type text. |
| `segment` | Column of type text. |
| `city` | Column of type text. |
| `state` | Column of type text. |
| `region` | Column of type text. |

## customers_base

| Column | Description |
|---|---|
| `customer_id` | Column of type text. |
| `customer_name` | Column of type text. |
| `segment` | Column of type text. |
| `city` | Column of type text. |
| `state` | Column of type text. |
| `region` | Column of type text. |

## customers_snapshot

| Column | Description |
|---|---|
| `customer_id` | Column of type text. |
| `customer_name` | Column of type text. |
| `segment` | Column of type text. |
| `city` | Column of type text. |
| `state` | Column of type text. |
| `region` | Column of type text. |
| `dbt_scd_id` | Column of type text. |
| `dbt_updated_at` | Column of type timestamp without time zone. |
| `dbt_valid_from` | Column of type timestamp without time zone. |
| `dbt_valid_to` | Column of type timestamp without time zone. |

## stg_superstore

| Column | Description |
|---|---|
| `row_id` | Unique row identifier Column of type integer. Must never be empty (not_null test). Each value must appear only once (unique test). |
| `order_id` | Column of type text. Must never be empty (not_null test). |
| `order_date` | Column of type date. Must never be empty (not_null test). |
| `customer_id` | Column of type text. Must never be empty (not_null test). |
| `product_id` | Column of type text. Must never be empty (not_null test). |
| `segment` | Column of type text. Checked by the accepted_values test. |
| `ship_mode` | Column of type text. Checked by the accepted_values test. |
| `region` | Column of type text. Checked by the accepted_values test. |
| `sales` | Column of type double precision. |
| `quantity` | Column of type integer. |
| `ship_date` | Column of type date. |
| `customer_name` | Column of type text. |
| `country` | Column of type text. |
| `city` | Column of type text. |
| `state` | Column of type text. |
| `postal_code` | Column of type text. |
| `category` | Column of type text. |
| `sub_category` | Column of type text. |
| `product_name` | Column of type text. |
| `discount` | Column of type double precision. |
| `profit` | Column of type double precision. |

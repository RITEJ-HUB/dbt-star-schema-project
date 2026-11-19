# Generated column documentation

_Generated only from manifest.json facts. Review before use._

## data_quality_superstore

| Column | Description |
|---|---|
| `total_lignes` | Column of type bigint. |
| `sales_nulles` | Column of type bigint. |
| `quantites_nulles` | Column of type bigint. |
| `remises_nulles` | Column of type bigint. |
| `profits_nuls` | Column of type bigint. |
| `lignes_incompletes` | Column of type bigint. |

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

## dim_ship_mode

| Column | Description |
|---|---|
| `ship_mode_key` | Surrogate key: md5 of ship_mode. Column of type text. Must never be empty (not_null test). Each value must appear only once (unique test). |
| `ship_mode` | Shipping mode name (for example Same Day, First Class, Second Class, Standard Class). Column of type text. |

## dim_date

| Column | Description |
|---|---|
| `date_key` | Surrogate key as an integer in YYYYMMDD format. Column of type integer. Must never be empty (not_null test). Each value must appear only once (unique test). |
| `full_date` | Calendar date. Column of type date. |
| `year` | Calendar year. Column of type integer. |
| `quarter` | Calendar quarter (1 to 4). Column of type integer. |
| `month` | Month number (1 to 12). Column of type integer. |
| `month_name` | Month name. Column of type text. |
| `day` | Day of the month. Column of type integer. |
| `day_name` | Day of the week name. Column of type text. |

## dim_product

| Column | Description |
|---|---|
| `product_key` | Surrogate key: md5 of product_id and product_name. Column of type text. Must never be empty (not_null test). Each value must appear only once (unique test). |
| `product_id` | Product ID from the source. Not unique on its own. Column of type text. |
| `product_name` | Product name from the source. Column of type text. |
| `category` | Product category. Column of type text. |
| `sub_category` | Product sub-category. Column of type text. |

## dim_geography

| Column | Description |
|---|---|
| `geography_key` | Surrogate key: md5 of country, state, city, postal_code and region. Column of type text. Must never be empty (not_null test). Each value must appear only once (unique test). |
| `country` | Country of the order. Column of type text. |
| `state` | State of the order. Column of type text. |
| `city` | City of the order. Column of type text. |
| `postal_code` | Postal code of the order, kept as text. Column of type text. |
| `region` | Sales region of the order. Column of type text. |

## fct_sales

| Column | Description |
|---|---|
| `row_id` | Identifier of the order line in the source. Defines the grain of the table. Column of type integer. Must never be empty (not_null test). Each value must appear only once (unique test). |
| `order_id` | Order identifier from the source. Degenerate dimension: it has no dimension table. Column of type text. Must never be empty (not_null test). |
| `customer_key` | Foreign key to dim_customer: the customer version valid on the order date. Column of type text. Must never be empty (not_null test). Every value must exist in `dim_customer`.`customer_key` (relationships test). |
| `product_key` | Foreign key to dim_product. Column of type text. Must never be empty (not_null test). Every value must exist in `dim_product`.`product_key` (relationships test). |
| `geography_key` | Foreign key to dim_geography. Column of type text. Must never be empty (not_null test). Every value must exist in `dim_geography`.`geography_key` (relationships test). |
| `ship_mode_key` | Foreign key to dim_ship_mode. Column of type text. Must never be empty (not_null test). Every value must exist in `dim_ship_mode`.`ship_mode_key` (relationships test). |
| `order_date_key` | Foreign key to dim_date, role order date. Column of type integer. Must never be empty (not_null test). Every value must exist in `dim_date`.`date_key` (relationships test). |
| `ship_date_key` | Foreign key to dim_date, role ship date. Column of type integer. Must never be empty (not_null test). Every value must exist in `dim_date`.`date_key` (relationships test). |
| `sales` | Sales amount of the order line. Additive measure. Column of type double precision. Must never be empty (not_null test). |
| `quantity` | Number of units on the order line. Additive measure. Column of type integer. |
| `discount` | Discount rate applied to the order line (for example 0.20). Non-additive: never sum it. Column of type double precision. |
| `profit` | Profit of the order line, negative when the line loses money. Additive measure. Column of type double precision. |

## int_customers_base

| Column | Description |
|---|---|
| `customer_id` | Column of type text. |
| `customer_name` | Column of type text. |
| `segment` | Column of type text. |
| `city` | Column of type text. |
| `state` | Column of type text. |
| `region` | Column of type text. |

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

## dim_customer

| Column | Description |
|---|---|
| `customer_key` | Surrogate key of one customer version: md5 of customer_id and dbt_valid_from. Column of type text. Must never be empty (not_null test). Each value must appear only once (unique test). |
| `customer_id` | Business key of the customer, taken from the source (Customer ID). Column of type text. |
| `customer_name` | Customer full name from the source. Column of type text. |
| `segment` | Customer segment (Consumer, Corporate or Home Office). This is the attribute tracked by the snapshot. Column of type text. |
| `valid_from` | Start date of this version. The first version of each customer is set to 1900-01-01. Column of type date. |
| `valid_to` | End date of this version, exclusive. The current version is set to 9999-12-31. Column of type date. |
| `is_current` | True for the latest version of the customer, false for closed versions. Column of type boolean. |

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

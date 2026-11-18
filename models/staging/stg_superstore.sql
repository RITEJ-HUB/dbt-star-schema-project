
{{ config(materialized='view') }}

SELECT
    NULLIF(TRIM("Row ID"::TEXT), '')::INTEGER AS row_id,
    TRIM("Order ID") AS order_id,
    TO_DATE(TRIM("Order Date"), 'MM/DD/YYYY') AS order_date,
    TO_DATE(TRIM("Ship Date"), 'MM/DD/YYYY') AS ship_date,
    TRIM("Ship Mode") AS ship_mode,
    TRIM("Customer ID") AS customer_id,
    TRIM("Customer Name") AS customer_name,
    TRIM("Segment") AS segment,
    TRIM("Country") AS country,
    TRIM("City") AS city,
    TRIM("State") AS state,
    "Postal Code"::TEXT AS postal_code,
    TRIM("Region") AS region,
    TRIM("Product ID") AS product_id,
    TRIM("Category") AS category,
    TRIM("Sub-Category") AS sub_category,
    TRIM("Product Name") AS product_name,
    "Sales" AS sales,
    "Quantity" AS quantity,
    "Discount" AS discount,
    "Profit" AS profit
FROM {{ ref('raw_superstore') }}
/*What this model does:
- Renames the 21 columns to consistent names such as order_date, customer_id, and product_name.
- Removes unnecessary spaces around text values.
- Converts row_id to an integer and postal_code to text.
- Creates a view, so the raw table remains unchanged.
Note: because Postal Code was imported as an integer, any leading zeros already lost during import cannot be restored by this model.*/
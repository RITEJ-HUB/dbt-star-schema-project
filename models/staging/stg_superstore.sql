
{{ config(materialized='view') }}

SELECT
    NULLIF(TRIM(REPLACE("Row ID"::TEXT, CHR(160), ' ')), '')::INTEGER AS row_id,
    TRIM(REPLACE("Order ID", CHR(160), ' ')) AS order_id,
    TO_DATE(TRIM("Order Date"), 'MM/DD/YYYY') AS order_date,
    TO_DATE(TRIM("Ship Date"), 'MM/DD/YYYY') AS ship_date,
    TRIM(REPLACE("Ship Mode", CHR(160), ' ')) AS ship_mode,
    TRIM(REPLACE("Customer ID", CHR(160), ' ')) AS customer_id,
    TRIM(REPLACE("Customer Name", CHR(160), ' ')) AS customer_name,
    TRIM(REPLACE("Segment", CHR(160), ' ')) AS segment,
    TRIM(REPLACE("Country", CHR(160), ' ')) AS country,
    TRIM(REPLACE("City", CHR(160), ' ')) AS city,
    TRIM(REPLACE("State", CHR(160), ' ')) AS state,
    LPAD(TRIM("Postal Code"::TEXT), 5, '0') AS postal_code,
    TRIM(REPLACE("Region", CHR(160), ' ')) AS region,
    TRIM(REPLACE("Product ID", CHR(160), ' ')) AS product_id,
    TRIM(REPLACE("Category", CHR(160), ' ')) AS category,
    TRIM(REPLACE("Sub-Category", CHR(160), ' ')) AS sub_category,
    TRIM(REPLACE("Product Name", CHR(160), ' ')) AS product_name,
    "Sales" AS sales,
    "Quantity" AS quantity,
    "Discount" AS discount,
    "Profit" AS profit
FROM {{ ref('raw_superstore') }}

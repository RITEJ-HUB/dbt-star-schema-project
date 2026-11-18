
{{ config(materialized='view') }}

SELECT DISTINCT ON (customer_id)
    customer_id,
    customer_name,
    segment,
    city,
    state,
    region
FROM {{ ref('stg_superstore') }}
ORDER BY customer_id, order_date DESC, row_id DESC
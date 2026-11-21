{{ config(materialized='view') }}

SELECT DISTINCT ON (customer_id)
    customer_id,
    {{ clean_text_cols(['customer_name']) }},
    segment
FROM {{ ref('stg_superstore') }}
ORDER BY customer_id, order_date DESC, row_id DESC
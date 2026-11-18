
{{ config(materialized='table') }}

select
    {{ scd2_columns('customer_key') }},
    customer_id,
    customer_name,
    {{ clean_text_cols(['segment', 'city', 'state', 'region']) }}
from {{ ref('customers_snapshot') }}
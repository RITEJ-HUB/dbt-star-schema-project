{{ config(materialized='table') }}
select distinct
    md5(product_id || '||' || product_name) as product_key,
    product_id,
    product_name,
    category,
    sub_category
from {{ ref('stg_superstore') }}

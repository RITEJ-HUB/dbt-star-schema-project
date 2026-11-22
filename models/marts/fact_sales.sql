
{{ config(
    materialized='incremental',
    unique_key='row_id',
    incremental_strategy='delete+insert'
) }}

select
    s.row_id,
    s.order_id,
    c.customer_key,
    md5(s.product_id || '||' || s.product_name) as product_key,
    md5(concat_ws('||', s.country, s.state, s.city, s.postal_code, s.region)) as geography_key,
    md5(s.ship_mode) as ship_mode_key,
    TO_CHAR(TO_DATE(s.order_date, 'MM/DD/YYYY'), 'YYYYMMDD')::INT AS order_date_key,
    TO_CHAR(TO_DATE(s.ship_date, 'MM/DD/YYYY'), 'YYYYMMDD')::INT AS ship_date_key,
    s.sales,
    s.quantity,
    s.discount,
    s.profit
from {{ ref('stg_superstore') }} s
left join {{ ref('dim_customer') }} c
    on s.customer_id = c.customer_id
    AND TO_DATE(s.order_date, 'MM/DD/YYYY') >= c.valid_from
    AND TO_DATE(s.order_date, 'MM/DD/YYYY') < c.valid_to
where s.sales is not null
{% if is_incremental() %}
    and s.row_id > (select coalesce(max(row_id), 0) from {{ this }})
{% endif %}

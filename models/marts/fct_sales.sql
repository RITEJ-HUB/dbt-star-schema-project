{{ config(
    materialized='incremental',
    unique_key='row_id',
    incremental_strategy='delete+insert'
) }}
select
    s.row_id,
    s.order_id,
    c.customer_key,
    md5(s.product_id || '||' || s.product_name)                                  as product_key,
    md5(concat_ws('||', s.country, s.state, s.city, s.postal_code, s.region))    as geography_key,
    md5(s.ship_mode)                                                             as ship_mode_key,
    to_char(s.order_date, 'YYYYMMDD')::int                                       as order_date_key,
    to_char(s.ship_date,  'YYYYMMDD')::int                                       as ship_date_key,
    s.sales,
    s.quantity,
    s.discount,
    s.profit
from {{ ref('stg_superstore') }} s
left join {{ ref('dim_customer') }} c
    on  s.customer_id = c.customer_id
    and s.order_date >= c.valid_from
    and s.order_date <  c.valid_to
{% if is_incremental() %}
where s.row_id > (select coalesce(max(row_id), 0) from {{ this }})
{% endif %}

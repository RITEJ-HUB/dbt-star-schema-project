{{ config(materialized='table') }}
select
    md5(customer_id || '||' || dbt_valid_from::text) as customer_key,
    customer_id,
    customer_name,
    segment,
    case
        when row_number() over (partition by customer_id order by dbt_valid_from) = 1
            then date '1900-01-01'
        else dbt_valid_from::date
    end                                              as valid_from,
    coalesce(dbt_valid_to::date, date '9999-12-31')  as valid_to,
    (dbt_valid_to is null)                           as is_current
from {{ ref('customers_snapshot') }}

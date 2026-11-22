
{{ config(materialized='table') }}

with bounds as (
    select
        least(
            min(to_date(order_date, 'MM/DD/YYYY')),
            min(to_date(ship_date, 'MM/DD/YYYY'))
        ) as d_min,
        greatest(
            max(to_date(order_date, 'MM/DD/YYYY')),
            max(to_date(ship_date, 'MM/DD/YYYY'))
        ) as d_max
    from {{ ref('stg_superstore') }}
),
calendar as (
    select
        generate_series(
            bounds.d_min,
            bounds.d_max,
            interval '1 day'
        )::date as d
    from bounds
)
select
    to_char(d, 'YYYYMMDD')::int as date_key,
    d as full_date,
    extract(year from d)::int as year,
    extract(quarter from d)::int as quarter,
    extract(month from d)::int as month,
    to_char(d, 'FMMonth') as month_name,
    extract(day from d)::int as day,
    to_char(d, 'FMDay') as day_name
from calendar

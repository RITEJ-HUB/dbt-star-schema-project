{{ config(materialized='table') }}
select distinct
    md5(ship_mode) as ship_mode_key,
    ship_mode
from {{ ref('stg_superstore') }}

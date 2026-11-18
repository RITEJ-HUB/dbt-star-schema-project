select 1
where (select count(*) from {{ ref('fact_sales') }}) <> (select count(*) from {{ ref('stg_superstore') }})
   or abs((select sum(sales) from {{ ref('fact_sales') }}) - (select sum(sales) from {{ ref('stg_superstore') }})) > 0.0001

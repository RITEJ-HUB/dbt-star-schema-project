
select 1
where
    (select count(*) from {{ ref('fact_sales') }})
    <>
    (select count(*)
     from {{ ref('stg_superstore') }}
     where sales is not null)

    or abs(
        (select coalesce(sum(sales), 0) from {{ ref('fact_sales') }})
        -
        (select coalesce(sum(sales), 0)
         from {{ ref('stg_superstore') }}
         where sales is not null)
    ) > 0.0001

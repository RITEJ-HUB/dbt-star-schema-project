select g.region, round(sum(f.sales), 2) as total_sales, round(sum(f.profit), 2) as total_profit
from {{ ref('fact_sales') }} f
join {{ ref('dim_geography') }} g on f.geography_key = g.geography_key
group by g.region
order by total_profit desc

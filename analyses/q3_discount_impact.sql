select f.discount, count(*) as order_lines, round(sum(f.sales), 2) as total_sales,
       round(sum(f.profit), 2) as total_profit,
       round(100 * sum(f.profit) / sum(f.sales), 1) as profit_margin_pct
from {{ ref('fact_sales') }} f
group by f.discount
order by f.discount

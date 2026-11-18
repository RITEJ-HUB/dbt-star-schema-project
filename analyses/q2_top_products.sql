select p.product_name, sum(f.quantity) as units_sold
from {{ ref('fact_sales') }} f
join {{ ref('dim_product') }} p on f.product_key = p.product_key
group by p.product_key, p.product_name
order by units_sold desc
limit 10

select sm.ship_mode, round(avg(sd.full_date - od.full_date), 2) as avg_days_to_ship
from {{ ref('fact_sales') }} f
join {{ ref('dim_date') }} od on f.order_date_key = od.date_key
join {{ ref('dim_date') }} sd on f.ship_date_key = sd.date_key
join {{ ref('dim_ship_mode') }} sm on f.ship_mode_key = sm.ship_mode_key
group by sm.ship_mode
order by avg_days_to_ship

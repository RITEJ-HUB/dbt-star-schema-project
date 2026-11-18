select distinct on ("Customer ID")
    "Customer ID"   as customer_id,
    "Customer Name" as customer_name,
    "Segment"       as segment,
    "City"          as city,
    "State"         as state,
    "Region"        as region
from {{ ref('raw_superstore') }}
order by "Customer ID", "Row ID"
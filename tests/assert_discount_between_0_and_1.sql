select row_id, discount
from {{ ref('stg_superstore') }}
where discount < 0 or discount > 1

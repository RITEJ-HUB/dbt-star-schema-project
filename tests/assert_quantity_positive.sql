select row_id, quantity
from {{ ref('stg_superstore') }}
where quantity <= 0

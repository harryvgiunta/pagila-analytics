select *
from {{ source('raw_input', 'records') }}

select count(*) as row_count
from {{ ref('stg_film') }}

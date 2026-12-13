select count(*) as failing_count
from {{ ref('pagila_analytics_row_count') }}
having count(*) <> 1
    or count(row_count) <> 1
    or min(row_count) <> (select count(*) from {{ source('raw_input', 'records') }})

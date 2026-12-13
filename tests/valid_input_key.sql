select staged."film_id" as failing_key
from {{ ref('stg_film') }} as staged
group by staged."film_id"
having staged."film_id" is null or count(*) > 1

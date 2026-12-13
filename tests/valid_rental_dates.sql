select rental_id, rented_at, returned_at
from {{ ref('stg_rental') }}
where returned_at < rented_at

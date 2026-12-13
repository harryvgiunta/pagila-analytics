select
    film_id,
    title,
    release_year,
    cast(rating as text) as rating,
    length as runtime_minutes,
    rental_duration as rental_days,
    cast(round(rental_rate * 100) as integer) as rental_rate_cents
from {{ ref('stg_film') }}

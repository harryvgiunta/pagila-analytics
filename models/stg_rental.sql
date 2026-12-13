select
    rental_id,
    inventory_id,
    customer_id,
    staff_id,
    rental_date as rented_at,
    return_date as returned_at
from {{ source('raw_input', 'rental') }}

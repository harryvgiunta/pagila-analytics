select
    payment_id,
    rental_id,
    customer_id as payer_id,
    payment_date as paid_at,
    -- Round each receipt before summing to avoid floating-point drift in SQLite.
    cast(round(amount * 100) as integer) as amount_cents
from {{ source('raw_input', 'payment') }}

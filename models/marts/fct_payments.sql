select
    p.payment_id,
    p.rental_id,
    p.payer_id,
    p.paid_at,
    i.film_id,
    i.store_id,
    p.amount_cents
from {{ ref('stg_payment') }} as p
join {{ ref('stg_rental') }} as r on r.rental_id = p.rental_id
join {{ ref('stg_inventory') }} as i on i.inventory_id = r.inventory_id

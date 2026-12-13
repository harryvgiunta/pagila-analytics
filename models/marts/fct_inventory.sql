select
    i.inventory_id,
    i.film_id,
    i.store_id,
    -- Count actual checkouts, not the empty row for an unrented copy.
    count(r.rental_id) as rental_count,
    case
        when count(r.rental_id) > count(r.returned_at) then 'rented'
        else 'available'
    end as stock_status
from {{ ref('stg_inventory') }} as i
left join {{ ref('stg_rental') }} as r on r.inventory_id = i.inventory_id
group by i.inventory_id, i.film_id, i.store_id

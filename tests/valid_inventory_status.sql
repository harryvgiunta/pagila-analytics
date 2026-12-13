-- A rented copy must have exactly one open checkout; an available copy has none.
select i.inventory_id, i.stock_status, count(r.rental_id) as open_rentals
from {{ ref('fct_inventory') }} as i
left join {{ ref('stg_rental') }} as r
    on r.inventory_id = i.inventory_id and r.returned_at is null
group by i.inventory_id, i.stock_status
having count(r.rental_id) <> case when i.stock_status = 'rented' then 1 else 0 end

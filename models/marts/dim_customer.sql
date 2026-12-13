select
    c.customer_id,
    c.first_name || ' ' || c.last_name as customer_name,
    c.joined_on,
    c.home_store_id,
    l.city,
    l.country
from {{ ref('stg_customer') }} as c
left join {{ ref('stg_location') }} as l on l.address_id = c.address_id

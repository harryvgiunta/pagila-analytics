select s.store_id, s.manager_staff_id, l.district, l.city, l.country
from {{ ref('stg_store') }} as s
left join {{ ref('stg_location') }} as l on l.address_id = s.address_id

select a.address_id, a.district, c.city, co.country
from {{ source('raw_input', 'address') }} as a
left join {{ source('raw_input', 'city') }} as c on c.city_id = a.city_id
left join {{ source('raw_input', 'country') }} as co on co.country_id = c.country_id

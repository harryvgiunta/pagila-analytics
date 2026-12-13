select staff_id, first_name, last_name, store_id as home_store_id
from {{ source('raw_input', 'staff') }}

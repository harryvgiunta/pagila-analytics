select
    customer_id,
    store_id as home_store_id,
    address_id,
    first_name,
    last_name,
    create_date as joined_on
from {{ source('raw_input', 'customer') }}

select payment_id, amount_cents
from {{ ref('stg_payment') }}
where amount_cents < 0

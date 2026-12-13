-- Check for rows lost or counted more than once along either join path.
with totals as (
    select
        count(*) as films,
        sum(copy_count) as copies,
        sum(rental_count) as rentals,
        sum(payment_count) as payments,
        sum(revenue_cents) as revenue_cents
    from {{ ref('fct_film_performance') }}
)
select *
from totals
where films <> (select count(*) from {{ ref('stg_film') }})
   or copies <> (select count(*) from {{ ref('stg_inventory') }})
   or rentals <> (select count(*) from {{ ref('stg_rental') }})
   or payments <> (select count(*) from {{ ref('stg_payment') }})
   or revenue_cents <> (select sum(amount_cents) from {{ ref('stg_payment') }})

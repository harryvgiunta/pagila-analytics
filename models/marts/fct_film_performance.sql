-- Joining copies directly to receipts would count each copy once per payment.
with stock as (
    select film_id, count(*) as copy_count, sum(rental_count) as rental_count
    from {{ ref('fct_inventory') }}
    group by film_id
),
sales as (
    select film_id, count(*) as payment_count, sum(amount_cents) as revenue_cents
    from {{ ref('fct_payments') }}
    group by film_id
)
select
    f.film_id,
    f.title,
    coalesce(stock.copy_count, 0) as copy_count,
    coalesce(stock.rental_count, 0) as rental_count,
    coalesce(sales.payment_count, 0) as payment_count,
    coalesce(sales.revenue_cents, 0) as revenue_cents
from {{ ref('dim_film') }} as f
left join stock on stock.film_id = f.film_id
left join sales on sales.film_id = f.film_id

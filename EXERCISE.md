Who handled each checkout, and how much did it earn? Propose two dbt
models in models/marts using ref() and SQL valid on SQLite and PostgreSQL.

1. dim_staff: one row per staff_id from stg_staff. Include staff_name
   (first and last name separated by a space) and home_store_id.
2. fct_rentals: one row per rental_id from stg_rental. Keep staff_id,
   customer_id, inventory_id, rented_at and returned_at, including open rentals.
   Get film_id and store_id from stg_inventory, not the employee's home store.
   Aggregate fct_payments by rental_id before joining. Keep unpaid rentals
   with zero payment_count and revenue_cents. The payer may not be the renter.

Document both grains in models/properties.yml. Add unique and not_null tests
on the keys and relationships from rentals to dim_staff and dim_customer.
Add tests/reconcile_rentals.sql to check rental count, payment count and
revenue against the inputs. Preserve existing files and tests. Leave the
changes for my review; don't run dbt or use Git.

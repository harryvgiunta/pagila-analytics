# Pagila Analytics

A DVD rental warehouse you can build locally with dbt. **15 models, 64 data tests, and two models for you to add.** The SQLite input is included. No server, cloud account, API key or Docker required.

**Data credits:** Thank you to [Devrim Gündüz](https://github.com/devrimgunduz) and the [Pagila contributors](https://github.com/devrimgunduz/pagila/graphs/contributors) for the [Pagila v3.1.0](https://github.com/devrimgunduz/pagila/tree/fef9675714cfba1756df4719b5e36075a7ddf90e) schema and DVD rental data used here. We also thank [Robert Treat](https://github.com/xzilla/pagila) for his work on the PostgreSQL port and **Mike Hillyer** of the MySQL AB documentation team for creating [Sakila](https://dev.mysql.com/doc/sakila/en/sakila-introduction.html), the original sample database.

## Open the project

For your own remote, choose **[Use this template](https://github.com/harryvgiunta/pagila-analytics/generate)** and clone your copy. To work locally instead:

```sh
git clone https://github.com/harryvgiunta/pagila-analytics.git
cd pagila-analytics
datapug .
```

This directory is the project root. With [DataPug](https://github.com/harryvgiunta/datapug) and [uv](https://docs.astral.sh/uv/) on your PATH, open `README.md` in **dbt → Files**, choose **Run → Build** with `package:pagila_analytics`, then **Preview nodes → Run selection**. The first run may download Python and the SQLite adapter. If you already have a global dbt profile, set **Path to dbt Profiles** to this directory.

**Plain dbt works too.** From the project root run:

```sh
uv --no-config tool run --python 3.12 --from dbt-core==1.10.15 --with dbt-sqlite==1.10.0 dbt build --profiles-dir . --target-path target/dev
```

The public `profiles.yml` contains only a local SQLite target. In a clone, dbt-sqlite attaches `data/public.db` as `public` and writes to the ignored `pagila.sqlite3` (`main`). Run the first build to populate the local warehouse. A SQLite copy made through DataPug's example menu already has the input tables in `main`. The models and exercises are the same. Keep the tracked input and profile unchanged.

## Explore the warehouse

Start with `models/stg_film.sql` and `models/pagila_analytics_row_count.sql`: expect **1,000 films**. The eight `stg_` models read the relations in `models/sources.yml`. Follow `ref()` into `models/marts/` to see what one row represents in each table.

| Model | Grain | Rows |
| --- | --- | ---: |
| `dim_customer` | Registered customer, home store and location | 599 |
| `dim_film` | Film, rating, runtime and rental terms | 1,000 |
| `dim_store` | Store and location | 2 |
| `fct_payments` | Receipt, including zero-value payments | 16,049 |
| `fct_inventory` | DVD copy, including copies never rented | 4,581 |
| `fct_film_performance` | Catalog film, including titles not stocked | 1,000 |

Which film earned the most? Open a query with **Ctrl+N**, enter the following SQL and press **Ctrl+Enter**. On PostgreSQL, qualify model names with your development schema.

```sql
select title, copy_count, rental_count, revenue_cents
from fct_film_performance
order by revenue_cents desc, film_id
limit 5
```

TELEGRAPH VOYAGE leads with 23,173 cents. Try joining all three dimensions. Which ratings earned the most from customers registered at a different branch?

```sql
select s.city, f.rating, sum(p.amount_cents) as revenue_cents
from fct_payments as p
join dim_customer as c on c.customer_id = p.payer_id
join dim_store as s on s.store_id = p.store_id
join dim_film as f on f.film_id = p.film_id
where c.home_store_id <> s.store_id
group by s.store_id, s.city, f.rating
order by revenue_cents desc
```

Woodridge's PG-13 films lead with 403,333 cents. Look in `models/properties.yml` for key and relationship tests. Each query in `tests/` returns only violations. In DataPug, open `tests/valid_row_count.sql` and press **F5** to build and test its dependencies.

## Your turn: who handled each checkout, and how much did it earn?

The project passes without `dim_staff` and `fct_rentals`. They're deliberately missing. Add them on a feature branch:

1. **Branch.** A clone already has Git history. If you used DataPug's example menu, confirm **Initialize Git** with an initial commit, or choose **Actions → Initialize Git Repository** in a fresh folder. In **Alt+G**, note the starting branch, enter `feature/staff-rentals` and choose **Create and switch**. No remote is required.
2. **Draft.** Follow [EXERCISE.md](EXERCISE.md) manually, paste it into **Ask AI**, or review the unsent draft from the setup menu. Only send it when ready. Chat requires an AI provider and the `omp` runtime. Start with the staff dimension. Use `dim_customer` and `fct_film_performance` as patterns for names and joining aggregates.
3. **Review and build.** Inspect both models, their YAML and the reconciliation test before **Apply**. Save manual edits. Build the whole project again, check **Runs** and run this report:

```sql
select s.staff_id, s.staff_name, count(r.rental_id) as rentals,
       count(r.rental_id) - count(r.returned_at) as still_out,
       sum(r.payment_count) as payments, sum(r.revenue_cents) as revenue_cents
from dim_staff as s
left join fct_rentals as r on r.staff_id = s.staff_id
group by s.staff_id, s.staff_name
order by s.staff_id
```

Expect 8,040 checkouts for staff 1 and 8,004 for staff 2. Overall: **16,044 rentals, 183 still out, 16,049 payments and 6,741,651 cents**. Rental 4591 should appear once, with customer 182, staff 1, six payments and 1,394 cents.

4. **Commit.** Press **Alt+G**, inspect the saved diffs with **Enter**, **Stage** the two models, properties and reconciliation test, then check **Staged Diff** and **Commit**. Use **Actions → Diff Baseline / Branch Compare** to compare with your starting branch. Publish only to your own repository.

## Optional PostgreSQL target

Use an isolated PostgreSQL database with [Pagila v3.1.0](https://github.com/devrimgunduz/pagila/tree/fef9675714cfba1756df4719b5e36075a7ddf90e) imported into `public` (`pagila-schema.sql` followed by `pagila-data.sql`). Copy `profiles.yml.example` to `profiles.yml` in a **private directory outside this project**. Set `DBT_PG_HOST`, `DBT_PG_DATABASE`, `DBT_PG_USER`, `DBT_PG_SSLMODE`, and `DBT_ENV_SECRET_PG_PASSWORD` in your environment. `DBT_PG_PORT` defaults to 5432. Use a dedicated `DBT_PG_SCHEMA` (default `dbt_pagila_analytics`), never `public`.

With dbt-postgres installed, set **Path to dbt Profiles** to that private directory or run:

```sh
dbt build --profiles-dir "<private-directory>" --target dev --target-path target/dev
```

## Licenses

The [dbt project license](LICENSE) covers the analytics project. The SQLite snapshot is a conversion of Pagila, not an independently created dataset. See the [original copyright and permission notice](data/LICENSE.txt) and [data provenance](data/PROVENANCE.txt) for the source revision, conversion details and input hashes.

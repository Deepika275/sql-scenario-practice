# SQL Scenario Practice

A hands-on PostgreSQL practice project built around a small retail business. Instead of isolated syntax drills, every question starts with a request from a team such as Finance, Operations, Marketing, or Customer Support.

The repository contains **120 scenario-based questions with answers** across eight learning tracks. Every scenario is followed immediately by a working PostgreSQL answer.

| Track | Questions | Main skills |
|---|---:|---|
| [Data Retrieval and Filtering](01-data-retrieval-filtering/questions.md) | 15 | Filtering, sorting, expressions, `CASE`, result shaping |
| [Aggregation and Grouping](02-aggregation-grouping/questions.md) | 15 | Summary functions, `GROUP BY`, `HAVING`, conditional aggregation |
| [SQL JOINs](03-joins/questions.md) | 15 | Inner, outer, self, cross, and anti-joins |
| [Subqueries](04-subqueries/questions.md) | 15 | Scalar, correlated, `EXISTS`, `ANY`, `ALL`, derived tables |
| [Common Table Expressions](05-ctes/questions.md) | 15 | Staged queries, date spines, recursive hierarchies |
| [Set Operators](06-set-operators/questions.md) | 15 | `UNION`, `UNION ALL`, `INTERSECT`, `EXCEPT` |
| [Window Functions](07-window-functions/questions.md) | 15 | Ranking, running totals, `LAG`, frames, gaps and islands |
| [Data Modification](08-data-modification/questions.md) | 15 | Inserts, updates, deletes, upserts, transactions |

## Repository structure

```text
sql-scenario-practice/
|-- database/
|   |-- schema.sql
|   `-- seed_data.sql
|-- 01-data-retrieval-filtering/
|   |-- questions.md
|   `-- starter.sql
|-- 02-aggregation-grouping/
|   |-- questions.md
|   `-- starter.sql
|-- 03-joins/
|   |-- questions.md
|   `-- starter.sql
|-- 04-subqueries/
|   |-- questions.md
|   `-- starter.sql
|-- 05-ctes/
|   |-- questions.md
|   `-- starter.sql
|-- 06-set-operators/
|   |-- questions.md
|   `-- starter.sql
|-- 07-window-functions/
|   |-- questions.md
|   `-- starter.sql
|-- 08-data-modification/
|   |-- questions.md
|   `-- starter.sql
|-- TOPICS.md
`-- README.md
```

## Getting started

This project targets **PostgreSQL 14+**.

1. Create an empty database named `sql_scenario_practice`.
2. Run `database/schema.sql`.
3. Run `database/seed_data.sql`.
4. Open the question file for a track.
5. Write each answer in that track's `starter.sql` file.

Example with `psql`:

```bash
createdb sql_scenario_practice
psql -d sql_scenario_practice -f database/schema.sql
psql -d sql_scenario_practice -f database/seed_data.sql
```

The setup scripts can be rerun: the schema script recreates the project tables, and the seed script clears and reloads the practice data.

## How to use the exercises

- Work through each folder in order if you are newer to SQL.
- Read the business request before looking at the expected columns.
- Try to write a clear query in `starter.sql` before reading the answer below the question.
- For JOIN and window questions, sketch the intermediate result before writing the final query.
- Keep notes about assumptions, especially for ties, missing values, and duplicate rows.

Each `questions.md` file follows the same pattern from 1 through 15: scenario, expected output, SQL answer, then the next scenario. The `starter.sql` files remain blank work areas for practice.

## Dataset notes

- Money values use `NUMERIC`, not floating-point types.
- `online_orders.total_amount` is stored for order-level reporting; `order_items` supports line-level calculations.
- The sales tables use slightly different column names on purpose so the set-operator exercises feel realistic.
- Some relationships are deliberately incomplete: there are customers without orders, products without sales, missing inventory rows, partial payments, one completed order without a successful payment, one imported orphan payment, and one shipping-address mismatch.
- The address/customer composite constraint is intentionally omitted so the mismatch can be queried; production systems should normally enforce that relationship.
- `returns.customer_id` is kept as a reporting convenience. Data-modification exercises should derive and validate it from the related order rather than trusting user input.
- The sample reporting date used in a few questions is **2026-11-30**, so results remain reproducible.

## Suggested learning path

After these eight tracks, continue with database design, reusable database objects, security, and performance. See [TOPICS.md](TOPICS.md) for the full roadmap.


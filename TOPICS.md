# SQL Topic Roadmap

Use this as a checklist after completing the scenario folders. The order moves from core querying to production-focused skills.

## 1. Foundations

- Relational databases, tables, rows, and columns
- Data types
- `SELECT` and column aliases
- `DISTINCT`
- `WHERE`
- Comparison and logical operators
- `ORDER BY`
- `LIMIT`, `TOP`, and `FETCH`
- `NULL`, `IS NULL`, and `COALESCE`

## 2. Expressions and built-in functions

- Arithmetic expressions
- `CASE`
- String functions
- Numeric functions
- Date and time functions
- `CAST` and type conversion

## 3. Aggregation

- `COUNT`, `SUM`, `AVG`, `MIN`, and `MAX`
- `GROUP BY`
- `HAVING`
- Conditional aggregation
- Grouping by dates and calculated expressions

## 4. JOINs

- `INNER JOIN`
- `LEFT JOIN` and `RIGHT JOIN`
- `FULL OUTER JOIN`
- `CROSS JOIN`
- Self joins
- Joining three or more tables
- One-to-many duplication
- Anti-joins and semi-joins

## 5. Set operations

- `UNION`
- `UNION ALL`
- `INTERSECT`
- `EXCEPT` or `MINUS`
- Column compatibility
- Duplicate handling

## 6. Subqueries

- Scalar subqueries
- Single-row and multi-row subqueries
- Subqueries in `WHERE`, `SELECT`, and `FROM`
- Correlated subqueries
- `IN` and `NOT IN`
- `EXISTS` and `NOT EXISTS`
- `ANY` and `ALL`
- Derived tables
- Rewriting subqueries as joins
- Avoiding `NULL` surprises with `NOT IN`

## 7. Common table expressions

- Basic CTEs
- Multiple CTEs
- Recursive CTEs
- CTEs versus derived tables
- Breaking a complex query into readable stages

## 8. Window functions

- `OVER`
- `PARTITION BY`
- Window ordering and frames
- `ROW_NUMBER`, `RANK`, and `DENSE_RANK`
- `LAG` and `LEAD`
- `FIRST_VALUE` and `LAST_VALUE`
- Running totals and moving averages
- `NTILE`, `PERCENT_RANK`, and `CUME_DIST`
- Gaps-and-islands problems

## 9. Data modification

- `INSERT`
- `UPDATE`
- `DELETE`
- `MERGE` (PostgreSQL 15+) and upsert patterns
- Transactions, commits, and rollbacks

## 10. Database design

- Primary and foreign keys
- Constraints
- Normalization
- One-to-one, one-to-many, and many-to-many relationships
- Junction tables
- Referential integrity

## 11. Reusable database objects

- Views
- Temporary tables
- Stored procedures
- User-defined functions
- Triggers

## 12. Performance and production skills

- Index fundamentals
- Reading execution plans
- Sargable filters
- Query optimization
- Transactions and isolation levels
- Locks and deadlocks
- Roles and permissions
- SQL injection prevention
- Dialect differences and portable SQL

## More subquery practice ideas

Extend the existing `04-subqueries` track with scenarios for:

1. Customers spending above the overall average
2. Products priced above their category average
3. Customers with no completed orders using `NOT EXISTS`
4. The latest order per customer with a correlated subquery
5. Employees handling more orders than their department average
6. Categories contributing more than 20% of revenue
7. Orders larger than every earlier order by the same customer
8. Products sold in all active sales months
9. Suppliers with at least one unsold product
10. Customers whose spend is above their city's average
11. A derived-table report of monthly channel totals
12. A scalar subquery showing overall revenue beside each month
13. `IN` versus `EXISTS` on customers with returns
14. `ANY` and `ALL` price comparisons
15. Rewriting a correlated subquery as a JOIN


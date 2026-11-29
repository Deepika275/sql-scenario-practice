# Data Modification and Transactions — 15 Scenarios

These exercises change data. Work in a disposable copy of the practice database, use transactions, and verify affected rows before committing.

### 01. Add a new prospect

Insert Jordan Bell (`jordan.bell@example.com`) from Austin, Texas, with lead source `Community Event` and created date `2026-11-30`. Return the new row.

**Practice focus:** `INSERT ... RETURNING`

### 02. Add a customer with defaults

Insert an active US customer while allowing the table's country default to apply. Return the generated customer ID and stored country.

**Practice focus:** defaults and identity values

### 03. Promote a prospect to customer

Use `INSERT ... SELECT` to copy prospect ID 2 into `customers`. Set signup date to `2026-11-30` and status to `Active`. Do not hard-code their name, email, city, or state.

**Practice focus:** `INSERT ... SELECT`

### 04. Correct an email address

Change one customer's email using `customer_id`, and return the ID plus old/new values. Use a transaction so the update can be reviewed before commit.

**Practice focus:** targeted `UPDATE`, transaction review

### 05. Apply a category price increase

Increase active `Home Office` product prices by 5%, rounded to two decimals. Return every changed product and price.

**Practice focus:** `UPDATE` with a lookup condition and `RETURNING`

### 06. Complete shipped paid orders

Change `Paid` orders with a non-null `shipped_date` to `Completed`. Return affected order IDs and dates. Explain why the seed data currently updates zero rows.

**Practice focus:** safe multi-condition update

### 07. Restock low inventory

For warehouse 1, add 10 units to inventory rows below their reorder level. Return product ID, old quantity, and new quantity.

**Practice focus:** calculated `UPDATE`

### 08. Upsert a warehouse inventory row

Insert inventory for product 114 at warehouse 1 with 12 units and reorder level 6. If the row exists, add 12 to its quantity instead of failing.

**Practice focus:** `INSERT ... ON CONFLICT DO UPDATE`

### 09. Create an order atomically

In one transaction, create an online order, two order items, and a successful payment. Capture the new order ID without assuming its value. Roll back everything if any step fails.

**Practice focus:** multi-table transaction and `RETURNING`

### 10. Use a savepoint during restocking

Start a transaction, restock product 113, create a savepoint, then attempt a second change you intentionally roll back to the savepoint. Commit only the valid restock.

**Practice focus:** `SAVEPOINT` and partial rollback

### 11. Cancel an unpaid pending order

Change pending orders with no successful payment to `Cancelled`. Use `NOT EXISTS`, return changed rows, and keep the work inside a transaction until verified.

**Practice focus:** `UPDATE` with a correlated condition

### 12. Record a full return safely

In one transaction, insert a return for a chosen order item and add a matching refunded payment record. Prevent the returned quantity from exceeding the purchased quantity.

**Practice focus:** validation plus multi-table transaction

### 13. Remove duplicate prospects

Assume duplicate prospect emails may exist. Keep the earliest row per email and delete later duplicates, returning what was removed. Make the comparison case-insensitive.

**Practice focus:** `DELETE` using a CTE and `ROW_NUMBER()`

### 14. Archive completed store orders

Copy completed store orders before `2026-07-01` to `archived_orders`, mapping `sale_id` to `order_id`, `sale_date` to `order_date`, and the channel to `Store`. Then delete only the source rows successfully copied. Make the operation idempotent and atomic.

**Practice focus:** `INSERT ... SELECT`, data movement, conflict handling, transaction safety

### 15. Clean up orphan payment imports

Delete payments whose `order_id` has no match in `online_orders`, return the deleted rows, and roll back after inspecting the result so the sample remains reusable.

**Practice focus:** anti-join delete, `RETURNING`, deliberate rollback


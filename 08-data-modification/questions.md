# Data Modification and Transactions — 15 Scenarios

These exercises change data. Work in a disposable copy of the practice database, use transactions, and verify affected rows before committing.

### 01. Add a new prospect

Insert Jordan Bell (`jordan.bell@example.com`) from Austin, Texas, with lead source `Community Event` and created date `2026-11-30`. Return the new row.

**Practice focus:** `INSERT ... RETURNING`

**Answer:**

```sql
BEGIN;

INSERT INTO prospects (
    full_name,
    email,
    city,
    state,
    lead_source,
    created_at
)
VALUES (
    'Jordan Bell',
    'jordan.bell@example.com',
    'Austin',
    'TX',
    'Community Event',
    DATE '2026-11-30'
)
RETURNING *;

-- Replace ROLLBACK with COMMIT after reviewing the inserted row.
ROLLBACK;
```

### 02. Add a customer with defaults

Insert an active US customer while allowing the table's country default to apply. Return the generated customer ID and stored country.

**Practice focus:** defaults and identity values

**Answer:**

```sql
BEGIN;

INSERT INTO customers (
    full_name,
    email,
    city,
    state,
    signup_date,
    customer_status
)
VALUES (
    'Riley Adams',
    'riley.adams@example.com',
    'Austin',
    'TX',
    DATE '2026-11-30',
    'Active'
)
RETURNING customer_id, country;

-- Replace ROLLBACK with COMMIT after reviewing the inserted row.
ROLLBACK;
```

### 03. Promote a prospect to customer

Use `INSERT ... SELECT` to copy prospect ID 2 into `customers`. Set signup date to `2026-11-30` and status to `Active`. Do not hard-code their name, email, city, or state.

**Practice focus:** `INSERT ... SELECT`

**Answer:**

```sql
BEGIN;

INSERT INTO customers (
    full_name,
    email,
    city,
    state,
    signup_date,
    customer_status
)
SELECT
    full_name,
    email,
    city,
    state,
    DATE '2026-11-30',
    'Active'
FROM prospects
WHERE prospect_id = 2
RETURNING customer_id, full_name, email, signup_date, customer_status;

-- Replace ROLLBACK with COMMIT after reviewing the inserted customer.
ROLLBACK;
```

### 04. Correct an email address

Change one customer's email using `customer_id`, and return the ID plus old/new values. Use a transaction so the update can be reviewed before commit.

**Practice focus:** targeted `UPDATE`, transaction review

**Answer:**

```sql
BEGIN;

WITH before_update AS MATERIALIZED (
    SELECT customer_id, email
    FROM customers
    WHERE customer_id = 1
    FOR UPDATE
),
updated AS (
    UPDATE customers c
    SET email = 'ava.turner+updated@gmail.com'
    FROM before_update b
    WHERE c.customer_id = b.customer_id
    RETURNING
        c.customer_id,
        b.email AS old_email,
        c.email AS new_email
)
SELECT * FROM updated;

-- Use COMMIT after reviewing the returned row.
ROLLBACK;
```

### 05. Apply a category price increase

Increase active `Home Office` product prices by 5%, rounded to two decimals. Return every changed product and price.

**Practice focus:** `UPDATE` with a lookup condition and `RETURNING`

**Answer:**

```sql
BEGIN;

WITH prices_before AS MATERIALIZED (
    SELECT p.product_id, p.unit_price
    FROM products p
    JOIN categories c ON c.category_id = p.category_id
    WHERE c.category_name = 'Home Office'
      AND p.is_active = TRUE
    FOR UPDATE OF p
)
UPDATE products p
SET unit_price = ROUND(p.unit_price * 1.05, 2)
FROM prices_before b
WHERE p.product_id = b.product_id
RETURNING
    p.product_id,
    p.product_name,
    b.unit_price AS old_price,
    p.unit_price AS new_price;

-- Replace ROLLBACK with COMMIT after reviewing the price changes.
ROLLBACK;
```

### 06. Complete shipped paid orders

Change `Paid` orders with a non-null `shipped_date` to `Completed`. Return affected order IDs and dates. Explain why the seed data currently updates zero rows.

**Practice focus:** safe multi-condition update

**Answer:**

```sql
BEGIN;

UPDATE online_orders
SET status = 'Completed'
WHERE status = 'Paid'
  AND shipped_date IS NOT NULL
RETURNING order_id, order_date, shipped_date, status;

-- The seed data returns zero rows because its only Paid order has no
-- shipped_date. Requiring both conditions prevents premature completion.

-- Replace ROLLBACK with COMMIT after reviewing the affected orders.
ROLLBACK;
```

### 07. Restock low inventory

For warehouse 1, add 10 units to inventory rows below their reorder level. Return product ID, old quantity, and new quantity.

**Practice focus:** calculated `UPDATE`

**Answer:**

```sql
BEGIN;

WITH stock_before AS MATERIALIZED (
    SELECT product_id, warehouse_id, quantity_on_hand
    FROM inventory
    WHERE warehouse_id = 1
      AND quantity_on_hand < reorder_level
    FOR UPDATE
)
UPDATE inventory i
SET quantity_on_hand = i.quantity_on_hand + 10
FROM stock_before b
WHERE i.product_id = b.product_id
  AND i.warehouse_id = b.warehouse_id
RETURNING
    i.product_id,
    b.quantity_on_hand AS old_quantity,
    i.quantity_on_hand AS new_quantity;

-- Replace ROLLBACK with COMMIT after reviewing the new quantities.
ROLLBACK;
```

### 08. Upsert a warehouse inventory row

Insert inventory for product 114 at warehouse 1 with 12 units and reorder level 6. If the row exists, add 12 to its quantity instead of failing.

**Practice focus:** `INSERT ... ON CONFLICT DO UPDATE`

**Answer:**

```sql
BEGIN;

INSERT INTO inventory (
    product_id,
    warehouse_id,
    quantity_on_hand,
    reorder_level
)
VALUES (114, 1, 12, 6)
ON CONFLICT (product_id, warehouse_id)
DO UPDATE SET
    quantity_on_hand = inventory.quantity_on_hand + EXCLUDED.quantity_on_hand,
    reorder_level = EXCLUDED.reorder_level
RETURNING *;

-- Replace ROLLBACK with COMMIT after reviewing the upserted row.
ROLLBACK;
```

### 09. Create an order atomically

In one transaction, create an online order, two order items, and a successful payment. Capture the new order ID without assuming its value. Roll back everything if any step fails.

**Practice focus:** multi-table transaction and `RETURNING`

**Answer:**

```sql
BEGIN;

WITH new_order AS (
    INSERT INTO online_orders (
        customer_id,
        employee_id,
        shipping_address_id,
        order_date,
        status,
        total_amount,
        shipped_date
    )
    VALUES (13, 2, 14, DATE '2026-11-30', 'Paid', 124.00, NULL)
    RETURNING order_id, total_amount
),
new_items AS (
    INSERT INTO order_items (
        order_id,
        product_id,
        quantity,
        unit_price,
        discount_pct
    )
    SELECT
        n.order_id,
        v.product_id,
        v.quantity,
        v.unit_price,
        v.discount_pct
    FROM new_order n
    CROSS JOIN (VALUES
        (102, 1, 89.00::numeric, 0.00::numeric),
        (103, 1, 35.00::numeric, 0.00::numeric)
    ) AS v(product_id, quantity, unit_price, discount_pct)
    RETURNING order_item_id
)
INSERT INTO payments (
    order_id,
    payment_date,
    amount,
    payment_method,
    status
)
SELECT
    order_id,
    DATE '2026-11-30',
    total_amount,
    'Credit Card',
    'Successful'
FROM new_order
RETURNING payment_id, order_id, amount;

COMMIT;
```

### 10. Use a savepoint during restocking

Start a transaction, restock product 113, create a savepoint, then attempt a second change you intentionally roll back to the savepoint. Commit only the valid restock.

**Practice focus:** `SAVEPOINT` and partial rollback

**Answer:**

```sql
BEGIN;

UPDATE inventory
SET quantity_on_hand = quantity_on_hand + 15
WHERE product_id = 113
  AND warehouse_id = 1;

SAVEPOINT valid_restock;

-- This second change is valid SQL but is intentionally not wanted.
UPDATE products
SET unit_price = 0
WHERE product_id = 113;

ROLLBACK TO SAVEPOINT valid_restock;
COMMIT;
```

### 11. Cancel an unpaid pending order

Change pending orders with no successful payment to `Cancelled`. Use `NOT EXISTS`, return changed rows, and keep the work inside a transaction until verified.

**Practice focus:** `UPDATE` with a correlated condition

**Answer:**

```sql
BEGIN;

UPDATE online_orders o
SET status = 'Cancelled'
WHERE o.status = 'Pending'
  AND NOT EXISTS (
      SELECT 1
      FROM payments p
      WHERE p.order_id = o.order_id
        AND p.status = 'Successful'
  )
RETURNING o.order_id, o.customer_id, o.order_date, o.status;

-- Replace ROLLBACK with COMMIT after reviewing the affected orders.
ROLLBACK;
```

### 12. Record a full return safely

In one transaction, insert a return for a chosen order item and add a matching refunded payment record. Prevent the returned quantity from exceeding the purchased quantity.

**Practice focus:** validation plus multi-table transaction

**Answer:**

```sql
BEGIN;

-- Lock the order item in its own statement. A competing return following
-- this pattern must wait, and its next statement receives a fresh snapshot.
SELECT order_item_id
FROM order_items
WHERE order_item_id = 24
FOR UPDATE;

WITH item_to_return AS (
    SELECT
        oi.order_item_id,
        oi.order_id,
        o.customer_id,
        original_payment.payment_method,
        oi.unit_price,
        oi.discount_pct,
        oi.quantity - COALESCE((
            SELECT SUM(r.quantity)
            FROM returns r
            WHERE r.order_item_id = oi.order_item_id
        ), 0) AS remaining_quantity
    FROM order_items oi
    JOIN online_orders o ON o.order_id = oi.order_id
    JOIN LATERAL (
        SELECT p.payment_method
        FROM payments p
        WHERE p.order_id = oi.order_id
          AND p.status = 'Successful'
        ORDER BY p.payment_date, p.payment_id
        LIMIT 1
    ) AS original_payment ON TRUE
    WHERE oi.order_item_id = 24
),
new_return AS (
    INSERT INTO returns (
        order_item_id,
        customer_id,
        return_date,
        quantity,
        refund_amount,
        reason
    )
    SELECT
        order_item_id,
        customer_id,
        DATE '2026-11-30',
        remaining_quantity,
        ROUND(
            remaining_quantity * unit_price * (1 - discount_pct / 100.0),
            2
        ),
        'Changed mind'
    FROM item_to_return
    WHERE remaining_quantity > 0
    RETURNING order_item_id, refund_amount
)
INSERT INTO payments (
    order_id,
    payment_date,
    amount,
    payment_method,
    status
)
SELECT
    i.order_id,
    DATE '2026-11-30',
    nr.refund_amount,
    i.payment_method,
    'Refunded'
FROM new_return nr
JOIN item_to_return i ON i.order_item_id = nr.order_item_id
RETURNING payment_id, order_id, amount, status;

COMMIT;
```

### 13. Remove duplicate prospects

Assume duplicate prospect emails may exist. Keep the earliest row per email and delete later duplicates, returning what was removed. Make the comparison case-insensitive.

**Practice focus:** `DELETE` using a CTE and `ROW_NUMBER()`

**Answer:**

```sql
BEGIN;

WITH ranked_prospects AS (
    SELECT
        prospect_id,
        ROW_NUMBER() OVER (
            PARTITION BY LOWER(email)
            ORDER BY created_at, prospect_id
        ) AS duplicate_number
    FROM prospects
),
deleted AS (
    DELETE FROM prospects p
    USING ranked_prospects r
    WHERE p.prospect_id = r.prospect_id
      AND r.duplicate_number > 1
    RETURNING p.*
)
SELECT * FROM deleted ORDER BY prospect_id;

-- Replace ROLLBACK with COMMIT after reviewing the duplicates.
ROLLBACK;
```

### 14. Archive completed store orders

Copy completed store orders before `2026-07-01` to `archived_orders`, mapping `sale_id` to `order_id`, `sale_date` to `order_date`, and the channel to `Store`. Then delete only the source rows successfully copied. Make the operation idempotent and atomic.

**Practice focus:** `INSERT ... SELECT`, data movement, conflict handling, transaction safety

**Answer:**

```sql
BEGIN;

WITH copied AS (
    INSERT INTO archived_orders (
        order_id,
        customer_id,
        order_date,
        status,
        sales_channel,
        total_amount
    )
    SELECT
        sale_id,
        customer_id,
        sale_date,
        status,
        'Store',
        total_amount
    FROM store_orders
    WHERE status = 'Completed'
      AND sale_date < DATE '2026-07-01'
    ON CONFLICT (order_id) DO NOTHING
    RETURNING order_id
)
DELETE FROM store_orders s
USING copied c
WHERE s.sale_id = c.order_id
RETURNING s.*;

COMMIT;
```

### 15. Clean up orphan payment imports

Delete payments whose `order_id` has no match in `online_orders`, return the deleted rows, and roll back after inspecting the result so the sample remains reusable.

**Practice focus:** anti-join delete, `RETURNING`, deliberate rollback

**Answer:**

```sql
BEGIN;

DELETE FROM payments p
WHERE NOT EXISTS (
    SELECT 1
    FROM online_orders o
    WHERE o.order_id = p.order_id
)
RETURNING p.*;

ROLLBACK;
```


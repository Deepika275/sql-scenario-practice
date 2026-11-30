# Set Operators — 15 Scenarios

Practice `UNION`, `UNION ALL`, `INTERSECT`, and `EXCEPT`. Pay attention to column order, compatible data types, duplicates, and final sorting.

### 01. Create one sales feed

Combine online and store orders into a single transaction feed. Preserve every row and identify the sales channel.

**Expected columns:** `transaction_id`, `customer_id`, `transaction_date`, `status`, `total_amount`, `sales_channel`  
**Practice focus:** `UNION ALL`

**Answer**

```sql
SELECT
    order_id AS transaction_id,
    customer_id,
    order_date AS transaction_date,
    status,
    total_amount,
    'Online' AS sales_channel
FROM online_orders

UNION ALL

SELECT
    sale_id AS transaction_id,
    customer_id,
    sale_date AS transaction_date,
    status,
    total_amount,
    'Store' AS sales_channel
FROM store_orders
ORDER BY transaction_date, transaction_id, sales_channel;
```

### 02. Build a combined contact list

Create one distinct email list from `customers` and `prospects`, even when an address exists in both.

**Expected columns:** `email`  
**Practice focus:** `UNION`

**Answer**

```sql
SELECT email
FROM customers

UNION

SELECT email
FROM prospects
ORDER BY email;
```

### 03. Combine current and archived online orders

Build a complete online history from `online_orders` and online rows in `archived_orders`. Preserve all source records.

**Expected columns:** `order_id`, `customer_id`, `order_date`, `status`, `total_amount`  
**Practice focus:** `UNION ALL`

**Answer**

```sql
SELECT order_id, customer_id, order_date, status, total_amount
FROM online_orders

UNION ALL

SELECT order_id, customer_id, order_date, status, total_amount
FROM archived_orders
WHERE sales_channel = 'Online'
ORDER BY order_date, order_id;
```

### 04. Reconstruct the full product catalog

Combine current and discontinued products. Align current and last prices and add `Active`, `Inactive`, or `Discontinued` as `catalog_status`.

**Expected columns:** `product_id`, `product_name`, `unit_price`, `catalog_status`  
**Practice focus:** aligned expressions with `UNION ALL`

**Answer**

```sql
SELECT
    product_id,
    product_name,
    unit_price,
    CASE WHEN is_active THEN 'Active' ELSE 'Inactive' END AS catalog_status
FROM products

UNION ALL

SELECT
    product_id,
    product_name,
    last_unit_price AS unit_price,
    'Discontinued' AS catalog_status
FROM discontinued_products
ORDER BY product_id;
```

### 05. Find every date with sales activity

Return a unique chronological list of dates with at least one online or store transaction.

**Expected columns:** `sales_date`  
**Practice focus:** duplicate removal with `UNION`

**Answer**

```sql
SELECT order_date AS sales_date
FROM online_orders

UNION

SELECT sale_date AS sales_date
FROM store_orders
ORDER BY sales_date;
```

### 06. Find customers who bought only online

Return customers who appear in completed online orders but not completed store orders.

**Expected columns:** `customer_id`  
**Practice focus:** `EXCEPT`

**Answer**

```sql
SELECT customer_id
FROM online_orders
WHERE status = 'Completed'

EXCEPT

SELECT customer_id
FROM store_orders
WHERE status = 'Completed'
  AND customer_id IS NOT NULL
ORDER BY customer_id;
```

### 07. Build a cancellation report

Combine cancelled online and store transactions, preserve every row, and identify the source channel.

**Expected columns:** `transaction_id`, `customer_id`, `transaction_date`, `total_amount`, `sales_channel`  
**Practice focus:** filtered `UNION ALL`

**Answer**

```sql
SELECT
    order_id AS transaction_id,
    customer_id,
    order_date AS transaction_date,
    total_amount,
    'Online' AS sales_channel
FROM online_orders
WHERE status = 'Cancelled'

UNION ALL

SELECT
    sale_id AS transaction_id,
    customer_id,
    sale_date AS transaction_date,
    total_amount,
    'Store' AS sales_channel
FROM store_orders
WHERE status = 'Cancelled'
ORDER BY transaction_date, transaction_id, sales_channel;
```

### 08. Create an open-order work queue

Combine `Paid` online orders with `Reserved` store orders. Give both a common label of `Needs attention` and keep the source channel.

**Expected columns:** `transaction_id`, `customer_id`, `transaction_date`, `queue_status`, `sales_channel`

**Answer**

```sql
SELECT
    order_id AS transaction_id,
    customer_id,
    order_date AS transaction_date,
    'Needs attention' AS queue_status,
    'Online' AS sales_channel
FROM online_orders
WHERE status = 'Paid'

UNION ALL

SELECT
    sale_id AS transaction_id,
    customer_id,
    sale_date AS transaction_date,
    'Needs attention' AS queue_status,
    'Store' AS sales_channel
FROM store_orders
WHERE status = 'Reserved'
ORDER BY transaction_date, transaction_id, sales_channel;
```

### 09. Compare channel totals

Create one summary row for completed online sales and one for completed store sales. Aggregate each branch before combining them.

**Expected columns:** `sales_channel`, `transaction_count`, `total_revenue`

**Answer**

```sql
SELECT
    'Online' AS sales_channel,
    COUNT(*) AS transaction_count,
    COALESCE(SUM(total_amount), 0) AS total_revenue
FROM online_orders
WHERE status = 'Completed'

UNION ALL

SELECT
    'Store' AS sales_channel,
    COUNT(*) AS transaction_count,
    COALESCE(SUM(total_amount), 0) AS total_revenue
FROM store_orders
WHERE status = 'Completed'
ORDER BY sales_channel;
```

### 10. Create an inventory exception list

Combine active products with fewer than 15 units and every discontinued product. Use `Low stock` or `Discontinued`; return `NULL` stock for discontinued items.

**Expected columns:** `product_id`, `product_name`, `stock_quantity`, `exception_reason`

**Answer**

```sql
SELECT
    product_id,
    product_name,
    stock_quantity,
    'Low stock' AS exception_reason
FROM products
WHERE is_active
  AND stock_quantity < 15

UNION ALL

SELECT
    product_id,
    product_name,
    NULL::integer AS stock_quantity,
    'Discontinued' AS exception_reason
FROM discontinued_products
ORDER BY product_id;
```

### 11. Review high-value transactions

Combine online and store transactions worth at least $100, preserve all rows, identify the channel, and sort the final result by amount descending.

**Expected columns:** `transaction_id`, `customer_id`, `transaction_date`, `total_amount`, `sales_channel`

**Answer**

```sql
SELECT
    order_id AS transaction_id,
    customer_id,
    order_date AS transaction_date,
    total_amount,
    'Online' AS sales_channel
FROM online_orders
WHERE total_amount >= 100

UNION ALL

SELECT
    sale_id AS transaction_id,
    customer_id,
    sale_date AS transaction_date,
    total_amount,
    'Store' AS sales_channel
FROM store_orders
WHERE total_amount >= 100
ORDER BY total_amount DESC, transaction_date, transaction_id;
```

### 12. Build a customer activity timeline

Combine completed online purchases with returns. Purchases are positive and refunds are negative. Show newest activity first.

**Expected columns:** `activity_id`, `customer_id`, `activity_date`, `activity_type`, `amount`

**Answer**

```sql
SELECT
    order_id AS activity_id,
    customer_id,
    order_date AS activity_date,
    'Purchase' AS activity_type,
    total_amount AS amount
FROM online_orders
WHERE status = 'Completed'

UNION ALL

SELECT
    return_id AS activity_id,
    customer_id,
    return_date AS activity_date,
    'Return' AS activity_type,
    -refund_amount AS amount
FROM returns
ORDER BY activity_date DESC, activity_id DESC, activity_type;
```

### 13. Prepare a year-end order export

Combine current and archived online orders from calendar year 2026, preserving every source row for audit purposes.

**Expected columns:** `order_id`, `customer_id`, `order_date`, `status`, `total_amount`

**Answer**

```sql
SELECT order_id, customer_id, order_date, status, total_amount
FROM online_orders
WHERE order_date >= DATE '2026-01-01'
  AND order_date < DATE '2027-01-01'

UNION ALL

SELECT order_id, customer_id, order_date, status, total_amount
FROM archived_orders
WHERE sales_channel = 'Online'
  AND order_date >= DATE '2026-01-01'
  AND order_date < DATE '2027-01-01'
ORDER BY order_date, order_id;
```

### 14. Explain `UNION` versus `UNION ALL`

Build a customer/prospect email list twice: once with `UNION` and once with `UNION ALL`. Compare the row counts and explain the difference in a SQL comment.

**Expected columns for each query:** `email`

**Answer**

```sql
-- UNION removes duplicate emails, so shared customer/prospect addresses appear once.
SELECT email
FROM customers
UNION
SELECT email
FROM prospects
ORDER BY email;

-- UNION ALL keeps every source row, so shared addresses can appear more than once.
SELECT email
FROM customers
UNION ALL
SELECT email
FROM prospects
ORDER BY email;

-- Compare the two list sizes directly.
WITH distinct_emails AS (
    SELECT email FROM customers
    UNION
    SELECT email FROM prospects
),
raw_emails AS (
    SELECT email FROM customers
    UNION ALL
    SELECT email FROM prospects
)
SELECT 'UNION' AS list_type, COUNT(*) AS row_count
FROM distinct_emails
UNION ALL
SELECT 'UNION ALL' AS list_type, COUNT(*) AS row_count
FROM raw_emails
ORDER BY list_type;
```

### 15. Identify cross-channel customers

Return customer IDs that have at least one completed online order and at least one completed store order.

**Expected columns:** `customer_id`  
**Practice focus:** `INTERSECT`

**Answer**

```sql
SELECT customer_id
FROM online_orders
WHERE status = 'Completed'

INTERSECT

SELECT customer_id
FROM store_orders
WHERE status = 'Completed'
  AND customer_id IS NOT NULL
ORDER BY customer_id;
```


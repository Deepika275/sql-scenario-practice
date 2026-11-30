# Aggregation and Grouping — 15 Scenarios

These exercises move from one-row summaries to grouped reports, `HAVING`, conditional aggregation, and multi-level business metrics.

### 01. Count registered customers

Customer Service wants the total number of customer accounts in the system.

**Expected columns:** `customer_count`

**Answer:**
```sql
SELECT COUNT(*) AS customer_count
FROM customers;
```

### 02. Summarize product prices

Create a one-row pricing summary for active products showing the lowest, highest, and average unit price. Round the average to two decimal places.

**Expected columns:** `lowest_price`, `highest_price`, `average_price`

**Answer:**
```sql
SELECT
    MIN(unit_price) AS lowest_price,
    MAX(unit_price) AS highest_price,
    ROUND(AVG(unit_price), 2) AS average_price
FROM products
WHERE is_active = TRUE;
```

### 03. Count online orders by status

Operations needs the number of online orders in each status. Show the most common status first.

**Expected columns:** `status`, `order_count`

**Answer:**
```sql
SELECT
    status,
    COUNT(*) AS order_count
FROM online_orders
GROUP BY status
ORDER BY order_count DESC, status ASC;
```

### 04. Count active customers by state

Count active customers in each state and sort from the largest customer group to the smallest.

**Expected columns:** `state`, `active_customer_count`

**Answer:**
```sql
SELECT
    state,
    COUNT(*) AS active_customer_count
FROM customers
WHERE customer_status = 'Active'
GROUP BY state
ORDER BY active_customer_count DESC, state ASC;
```

### 05. Summarize products by category

For each `category_id`, return the number of active products and their average unit price. Round the average to two decimals.

**Expected columns:** `category_id`, `active_product_count`, `average_unit_price`

**Answer:**
```sql
SELECT
    category_id,
    COUNT(*) AS active_product_count,
    ROUND(AVG(unit_price), 2) AS average_unit_price
FROM products
WHERE is_active = TRUE
GROUP BY category_id
ORDER BY category_id ASC;
```

### 06. Calculate completed sales by store

For each store, calculate its number of completed transactions, total revenue, and average transaction value. Include only rows whose status is `Completed`.

**Expected columns:** `store_id`, `transaction_count`, `total_revenue`, `average_transaction_value`

**Answer:**
```sql
SELECT
    store_id,
    COUNT(*) AS transaction_count,
    SUM(total_amount) AS total_revenue,
    ROUND(AVG(total_amount), 2) AS average_transaction_value
FROM store_orders
WHERE status = 'Completed'
GROUP BY store_id
ORDER BY store_id ASC;
```

### 07. Find categories with limited stock

Calculate total units in stock for each category and return only categories whose combined stock is below 100 units.

**Expected columns:** `category_id`, `total_units_in_stock`

**Answer:**
```sql
SELECT
    category_id,
    SUM(stock_quantity) AS total_units_in_stock
FROM products
GROUP BY category_id
HAVING SUM(stock_quantity) < 100
ORDER BY total_units_in_stock ASC, category_id ASC;
```

### 08. Summarize monthly online sales

For each calendar month, calculate the number of completed online orders, total revenue, and average order value. Show the earliest month first.

**Expected columns:** `order_month`, `order_count`, `total_revenue`, `average_order_value`

**Answer:**
```sql
SELECT
    DATE_TRUNC('month', order_date)::DATE AS order_month,
    COUNT(*) AS order_count,
    SUM(total_amount) AS total_revenue,
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM online_orders
WHERE status = 'Completed'
GROUP BY DATE_TRUNC('month', order_date)::DATE
ORDER BY order_month ASC;
```

### 09. Identify repeat online customers

Find customers who placed at least three online orders, regardless of status. Include their first order date, latest order date, and order count.

**Expected columns:** `customer_id`, `first_order_date`, `latest_order_date`, `order_count`

**Answer:**
```sql
SELECT
    customer_id,
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS latest_order_date,
    COUNT(*) AS order_count
FROM online_orders
GROUP BY customer_id
HAVING COUNT(*) >= 3
ORDER BY order_count DESC, customer_id ASC;
```

### 10. Find high-spending online customers

Calculate completed online spending per customer. Return only customers with at least $500 in completed orders, highest spend first.

**Expected columns:** `customer_id`, `completed_order_count`, `total_spend`

**Answer:**
```sql
SELECT
    customer_id,
    COUNT(*) AS completed_order_count,
    SUM(total_amount) AS total_spend
FROM online_orders
WHERE status = 'Completed'
GROUP BY customer_id
HAVING SUM(total_amount) >= 500
ORDER BY total_spend DESC, customer_id ASC;
```

### 11. Measure discount impact by order

Using `order_items`, calculate every order's value before discounts, total discount amount, and final value. Round monetary results to two decimals.

**Expected columns:** `order_id`, `gross_amount`, `discount_amount`, `net_amount`

**Answer:**
```sql
SELECT
    order_id,
    ROUND(SUM(quantity * unit_price), 2) AS gross_amount,
    ROUND(
        SUM(quantity * unit_price * discount_pct / 100),
        2
    ) AS discount_amount,
    ROUND(
        SUM(quantity * unit_price * (1 - discount_pct / 100)),
        2
    ) AS net_amount
FROM order_items
GROUP BY order_id
ORDER BY order_id ASC;
```

### 12. Create a customer-status dashboard

For each state, use conditional aggregation to count active customers, inactive customers, and all customers.

**Expected columns:** `state`, `active_customers`, `inactive_customers`, `total_customers`

**Answer:**
```sql
SELECT
    state,
    COUNT(*) FILTER (
        WHERE customer_status = 'Active'
    ) AS active_customers,
    COUNT(*) FILTER (
        WHERE customer_status = 'Inactive'
    ) AS inactive_customers,
    COUNT(*) AS total_customers
FROM customers
GROUP BY state
ORDER BY state ASC;
```

### 13. Analyze return reasons

For each return reason, calculate return count, total refunded, and average refund. Include only reasons used at least twice.

**Expected columns:** `reason`, `return_count`, `total_refunded`, `average_refund`

**Answer:**
```sql
SELECT
    reason,
    COUNT(*) AS return_count,
    SUM(refund_amount) AS total_refunded,
    ROUND(AVG(refund_amount), 2) AS average_refund
FROM returns
GROUP BY reason
HAVING COUNT(*) >= 2
ORDER BY return_count DESC, reason ASC;
```

### 14. Compare online order outcomes by month

Build a monthly report that counts completed, cancelled, refunded, and open orders. Treat `Paid` and `Pending` as open.

**Expected columns:** `order_month`, `completed_orders`, `cancelled_orders`, `refunded_orders`, `open_orders`, `total_orders`

**Answer:**
```sql
SELECT
    DATE_TRUNC('month', order_date)::DATE AS order_month,
    COUNT(*) FILTER (
        WHERE status = 'Completed'
    ) AS completed_orders,
    COUNT(*) FILTER (
        WHERE status = 'Cancelled'
    ) AS cancelled_orders,
    COUNT(*) FILTER (
        WHERE status = 'Refunded'
    ) AS refunded_orders,
    COUNT(*) FILTER (
        WHERE status IN ('Paid', 'Pending')
    ) AS open_orders,
    COUNT(*) AS total_orders
FROM online_orders
GROUP BY DATE_TRUNC('month', order_date)::DATE
ORDER BY order_month ASC;
```

### 15. Find large multi-product orders

Group `order_items` by order. Return orders containing at least two distinct products and more than three total units, including their net value after discounts.

**Expected columns:** `order_id`, `distinct_product_count`, `total_units`, `net_order_value`

**Answer:**
```sql
SELECT
    order_id,
    COUNT(DISTINCT product_id) AS distinct_product_count,
    SUM(quantity) AS total_units,
    ROUND(
        SUM(quantity * unit_price * (1 - discount_pct / 100)),
        2
    ) AS net_order_value
FROM order_items
GROUP BY order_id
HAVING COUNT(DISTINCT product_id) >= 2
   AND SUM(quantity) > 3
ORDER BY order_id ASC;
```


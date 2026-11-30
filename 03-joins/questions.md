# SQL JOINs — 15 Scenarios

The questions progress from two-table joins to self joins, anti-joins, pre-aggregated joins, and data-quality checks.

### 01. Customer order directory

Customer Service needs every online order with the customer who placed it. Include only orders connected to a valid customer and sort newest first.

**Expected columns:** `order_id`, `order_date`, `customer_name`, `status`  
**JOIN focus:** `INNER JOIN`

**Answer**

```sql
SELECT
    o.order_id,
    o.order_date,
    c.full_name AS customer_name,
    o.status
FROM online_orders AS o
INNER JOIN customers AS c
    ON c.customer_id = o.customer_id
ORDER BY o.order_date DESC, o.order_id DESC;
```

### 02. Product catalog with categories

Merchandising wants a readable list of active products with valid category records.

**Expected columns:** `product_id`, `product_name`, `category_name`, `unit_price`  
**JOIN focus:** `INNER JOIN`

**Answer**

```sql
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.unit_price
FROM products AS p
INNER JOIN categories AS c
    ON c.category_id = p.category_id
WHERE p.is_active = TRUE
ORDER BY c.category_name, p.product_name;
```

### 03. Detailed completed-order lines

Finance needs completed orders at line-item level. Show the customer, product, quantity, price, and line total after discount.

**Expected columns:** `order_id`, `order_date`, `customer_name`, `product_name`, `quantity`, `unit_price`, `line_total`  
**JOIN focus:** multiple `INNER JOIN`s

**Answer**

```sql
SELECT
    o.order_id,
    o.order_date,
    c.full_name AS customer_name,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    ROUND(
        oi.quantity * oi.unit_price * (1 - COALESCE(oi.discount_pct, 0) / 100),
        2
    ) AS line_total
FROM online_orders AS o
INNER JOIN customers AS c
    ON c.customer_id = o.customer_id
INNER JOIN order_items AS oi
    ON oi.order_id = o.order_id
INNER JOIN products AS p
    ON p.product_id = oi.product_id
WHERE o.status = 'Completed'
ORDER BY o.order_date, o.order_id, oi.order_item_id;
```

### 04. Customers with or without orders

Marketing wants one row per customer, including customers who never ordered. Their `order_count` must be zero.

**Expected columns:** `customer_id`, `customer_name`, `email`, `order_count`  
**JOIN focus:** `LEFT JOIN`

**Answer**

```sql
SELECT
    c.customer_id,
    c.full_name AS customer_name,
    c.email,
    COUNT(o.order_id) AS order_count
FROM customers AS c
LEFT JOIN online_orders AS o
    ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name, c.email
ORDER BY order_count DESC, customer_name;
```

### 05. Products that have never sold

Inventory needs active products that have never appeared in `order_items`. Include the category when available.

**Expected columns:** `product_id`, `product_name`, `category_name`, `unit_price`  
**JOIN focus:** `LEFT JOIN` anti-join

**Answer**

```sql
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.unit_price
FROM products AS p
LEFT JOIN categories AS c
    ON c.category_id = p.category_id
LEFT JOIN order_items AS oi
    ON oi.product_id = p.product_id
WHERE p.is_active = TRUE
  AND oi.order_item_id IS NULL
ORDER BY p.product_name;
```

### 06. Order payment check

Accounting wants every online order compared with successful payments. Calculate the line-item order total, successful amount paid, and remaining balance. Avoid multiplying totals when an order has several items and payments.

**Expected columns:** `order_id`, `order_total`, `amount_paid`, `remaining_balance`  
**JOIN focus:** pre-aggregated `LEFT JOIN`s

**Answer**

```sql
SELECT
    o.order_id,
    COALESCE(ot.order_total, 0) AS order_total,
    COALESCE(pt.amount_paid, 0) AS amount_paid,
    COALESCE(ot.order_total, 0) - COALESCE(pt.amount_paid, 0)
        AS remaining_balance
FROM online_orders AS o
LEFT JOIN (
    SELECT
        oi.order_id,
        ROUND(SUM(
            oi.quantity * oi.unit_price
            * (1 - COALESCE(oi.discount_pct, 0) / 100)
        ), 2) AS order_total
    FROM order_items AS oi
    GROUP BY oi.order_id
) AS ot
    ON ot.order_id = o.order_id
LEFT JOIN (
    SELECT
        p.order_id,
        SUM(p.amount) AS amount_paid
    FROM payments AS p
    WHERE p.status = 'Successful'
    GROUP BY p.order_id
) AS pt
    ON pt.order_id = o.order_id
ORDER BY o.order_id;
```

### 07. Shipping-address audit

Operations must verify that each shipping address belongs to the customer placing the order. Label each order `Valid`, `Missing`, or `Mismatch`.

**Expected columns:** `order_id`, `customer_name`, `shipping_city`, `shipping_state`, `address_check`  
**JOIN focus:** `INNER JOIN` plus `LEFT JOIN`

**Answer**

```sql
SELECT
    o.order_id,
    c.full_name AS customer_name,
    a.city AS shipping_city,
    a.state AS shipping_state,
    CASE
        WHEN a.address_id IS NULL THEN 'Missing'
        WHEN a.customer_id = o.customer_id THEN 'Valid'
        ELSE 'Mismatch'
    END AS address_check
FROM online_orders AS o
INNER JOIN customers AS c
    ON c.customer_id = o.customer_id
LEFT JOIN addresses AS a
    ON a.address_id = o.shipping_address_id
ORDER BY o.order_id;
```

### 08. Employee and department directory

Human Resources wants all employees, including people without a department. Display `Unassigned` when no department exists.

**Expected columns:** `employee_id`, `employee_name`, `department_name`  
**JOIN focus:** `LEFT JOIN`

**Answer**

```sql
SELECT
    e.employee_id,
    e.full_name AS employee_name,
    COALESCE(d.department_name, 'Unassigned') AS department_name
FROM employees AS e
LEFT JOIN departments AS d
    ON d.department_id = e.department_id
ORDER BY department_name, employee_name;
```

### 09. Employee-manager reporting lines

Management needs every employee with their manager and department. Display `No Manager` for top-level employees.

**Expected columns:** `employee_id`, `employee_name`, `manager_name`, `department_name`  
**JOIN focus:** self `LEFT JOIN`

**Answer**

```sql
SELECT
    e.employee_id,
    e.full_name AS employee_name,
    COALESCE(m.full_name, 'No Manager') AS manager_name,
    COALESCE(d.department_name, 'Unassigned') AS department_name
FROM employees AS e
LEFT JOIN employees AS m
    ON m.employee_id = e.manager_id
LEFT JOIN departments AS d
    ON d.department_id = e.department_id
ORDER BY e.employee_id;
```

### 10. Customer referral relationships

Growth wants customers who were referred by another customer. Show both names and signup dates, plus the days between signups.

**Expected columns:** `referred_customer`, `referrer`, `referred_signup_date`, `referrer_signup_date`, `days_between_signups`  
**JOIN focus:** self `INNER JOIN`

**Answer**

```sql
SELECT
    referred.full_name AS referred_customer,
    referrer.full_name AS referrer,
    referred.signup_date AS referred_signup_date,
    referrer.signup_date AS referrer_signup_date,
    referred.signup_date - referrer.signup_date AS days_between_signups
FROM customers AS referred
INNER JOIN customers AS referrer
    ON referrer.customer_id = referred.referred_by_customer_id
ORDER BY referred.signup_date, referred.customer_id;
```

### 11. Supplier product coverage

Procurement wants every supplier, including suppliers with no active products. Count active products and calculate their average price.

**Expected columns:** `supplier_id`, `supplier_name`, `country`, `active_product_count`, `average_unit_price`  
**JOIN focus:** `LEFT JOIN` with conditional aggregation

**Answer**

```sql
SELECT
    s.supplier_id,
    s.supplier_name,
    s.country,
    COUNT(p.product_id) AS active_product_count,
    ROUND(AVG(p.unit_price), 2) AS average_unit_price
FROM suppliers AS s
LEFT JOIN products AS p
    ON p.supplier_id = s.supplier_id
   AND p.is_active = TRUE
GROUP BY s.supplier_id, s.supplier_name, s.country
ORDER BY s.supplier_name;
```

### 12. Category sales scorecard

Leadership needs every category, including categories with no sales. Count distinct completed orders, units sold, and net line-item revenue.

**Expected columns:** `category_id`, `category_name`, `completed_order_count`, `units_sold`, `revenue`  
**JOIN focus:** chained `LEFT JOIN`s with careful filters

**Answer**

```sql
SELECT
    c.category_id,
    c.category_name,
    COUNT(DISTINCT o.order_id) AS completed_order_count,
    COALESCE(SUM(oi.quantity) FILTER (
        WHERE o.order_id IS NOT NULL
    ), 0) AS units_sold,
    COALESCE(ROUND(SUM(
        oi.quantity * oi.unit_price
        * (1 - COALESCE(oi.discount_pct, 0) / 100)
    ) FILTER (
        WHERE o.order_id IS NOT NULL
    ), 2), 0) AS revenue
FROM categories AS c
LEFT JOIN products AS p
    ON p.category_id = c.category_id
LEFT JOIN order_items AS oi
    ON oi.product_id = p.product_id
LEFT JOIN online_orders AS o
    ON o.order_id = oi.order_id
   AND o.status = 'Completed'
GROUP BY c.category_id, c.category_name
ORDER BY c.category_name;
```

### 13. Warehouse stock-coverage matrix

Create every active-product and warehouse combination, even when no inventory row exists. Missing inventory is `Out of Stock`. For existing rows, use `Low Stock` when quantity is less than or equal to its reorder level and `Healthy` otherwise.

**Expected columns:** `product_id`, `product_name`, `warehouse_id`, `warehouse_name`, `quantity_on_hand`, `stock_status`  
**JOIN focus:** `CROSS JOIN` followed by `LEFT JOIN`

**Answer**

```sql
SELECT
    p.product_id,
    p.product_name,
    w.warehouse_id,
    w.warehouse_name,
    COALESCE(i.quantity_on_hand, 0) AS quantity_on_hand,
    CASE
        WHEN i.product_id IS NULL THEN 'Out of Stock'
        WHEN i.quantity_on_hand <= i.reorder_level THEN 'Low Stock'
        ELSE 'Healthy'
    END AS stock_status
FROM products AS p
CROSS JOIN warehouses AS w
LEFT JOIN inventory AS i
    ON i.product_id = p.product_id
   AND i.warehouse_id = w.warehouse_id
WHERE p.is_active = TRUE
ORDER BY p.product_id, w.warehouse_id;
```

### 14. Return impact by order line

Returns needs every order item, including items never returned. Sum repeated returns and show quantities purchased, returned, and kept, plus `Not Returned`, `Partially Returned`, or `Fully Returned`.

**Expected columns:** `order_id`, `customer_name`, `product_name`, `quantity_purchased`, `quantity_returned`, `quantity_kept`, `return_status`  
**JOIN focus:** multiple joins plus a pre-aggregated `LEFT JOIN`

**Answer**

```sql
SELECT
    o.order_id,
    c.full_name AS customer_name,
    p.product_name,
    oi.quantity AS quantity_purchased,
    COALESCE(r.quantity_returned, 0) AS quantity_returned,
    GREATEST(oi.quantity - COALESCE(r.quantity_returned, 0), 0)
        AS quantity_kept,
    CASE
        WHEN COALESCE(r.quantity_returned, 0) = 0 THEN 'Not Returned'
        WHEN r.quantity_returned >= oi.quantity THEN 'Fully Returned'
        ELSE 'Partially Returned'
    END AS return_status
FROM order_items AS oi
INNER JOIN online_orders AS o
    ON o.order_id = oi.order_id
INNER JOIN customers AS c
    ON c.customer_id = o.customer_id
INNER JOIN products AS p
    ON p.product_id = oi.product_id
LEFT JOIN (
    SELECT
        r.order_item_id,
        SUM(r.quantity) AS quantity_returned
    FROM returns AS r
    GROUP BY r.order_item_id
) AS r
    ON r.order_item_id = oi.order_item_id
ORDER BY o.order_id, oi.order_item_id;
```

### 15. Missing order-payment relationships

Data Quality needs orders with no payment record and imported payments whose `order_id` matches no order. Label each issue and return only mismatches.

**Expected columns:** `order_id`, `payment_id`, `payment_date`, `amount`, `issue_type`  
**JOIN focus:** `FULL OUTER JOIN`

**Answer**

```sql
SELECT
    COALESCE(o.order_id, p.order_id) AS order_id,
    p.payment_id,
    p.payment_date,
    p.amount,
    CASE
        WHEN o.order_id IS NULL THEN 'Payment Without Order'
        ELSE 'Order Without Payment'
    END AS issue_type
FROM online_orders AS o
FULL OUTER JOIN payments AS p
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL
   OR p.payment_id IS NULL
ORDER BY order_id, payment_id;
```


# Subqueries — 15 Scenarios

Practice scalar, list, correlated, derived-table, `EXISTS`, `ANY`, `ALL`, and relational-division subqueries.

### 01. Products above the catalog average

Review active products priced above the average active-product price. Show the catalog average beside each result.

**Expected columns:** `product_id`, `product_name`, `unit_price`, `catalog_average_price`  
**Practice focus:** scalar subquery

**Answer**

```sql
SELECT
    p.product_id,
    p.product_name,
    p.unit_price,
    (
        SELECT ROUND(AVG(p_avg.unit_price), 2)
        FROM products AS p_avg
        WHERE p_avg.is_active = TRUE
    ) AS catalog_average_price
FROM products AS p
WHERE p.is_active = TRUE
  AND p.unit_price > (
      SELECT AVG(p_avg.unit_price)
      FROM products AS p_avg
      WHERE p_avg.is_active = TRUE
  )
ORDER BY p.unit_price DESC, p.product_id;
```

### 02. Customers who completed an order

Return each customer with at least one completed online order. Do not join `customers` to `online_orders` in the outer query.

**Expected columns:** `customer_id`, `full_name`, `email`  
**Practice focus:** `IN`

**Answer**

```sql
SELECT
    c.customer_id,
    c.full_name,
    c.email
FROM customers AS c
WHERE c.customer_id IN (
    SELECT o.customer_id
    FROM online_orders AS o
    WHERE o.status = 'Completed'
)
ORDER BY c.customer_id;
```

### 03. Products never ordered

Return active products absent from `order_items`, without a join in the outer query.

**Expected columns:** `product_id`, `product_name`, `unit_price`  
**Practice focus:** correlated `NOT EXISTS`

**Answer**

```sql
SELECT
    p.product_id,
    p.product_name,
    p.unit_price
FROM products AS p
WHERE p.is_active = TRUE
  AND NOT EXISTS (
      SELECT 1
      FROM order_items AS oi
      WHERE oi.product_id = p.product_id
  )
ORDER BY p.product_name;
```

### 04. Orders on the latest order date

Find the latest date in `online_orders` and return every order placed that day.

**Expected columns:** `order_id`, `customer_id`, `order_date`, `status`  
**Practice focus:** scalar aggregate subquery

**Answer**

```sql
SELECT
    o.order_id,
    o.customer_id,
    o.order_date,
    o.status
FROM online_orders AS o
WHERE o.order_date = (
    SELECT MAX(latest.order_date)
    FROM online_orders AS latest
)
ORDER BY o.order_id;
```

### 05. Suppliers with active products

Return suppliers that provide at least one active product, with no duplicate supplier rows.

**Expected columns:** `supplier_id`, `supplier_name`, `country`  
**Practice focus:** correlated `EXISTS`

**Answer**

```sql
SELECT
    s.supplier_id,
    s.supplier_name,
    s.country
FROM suppliers AS s
WHERE EXISTS (
    SELECT 1
    FROM products AS p
    WHERE p.supplier_id = s.supplier_id
      AND p.is_active = TRUE
)
ORDER BY s.supplier_name;
```

### 06. Products above their category average

Compare every active product with the average active-product price in its own category. Exclude uncategorized products.

**Expected columns:** `product_id`, `product_name`, `category_id`, `unit_price`, `category_average_price`  
**Practice focus:** correlated scalar subquery

**Answer**

```sql
SELECT
    p.product_id,
    p.product_name,
    p.category_id,
    p.unit_price,
    (
        SELECT ROUND(AVG(peer.unit_price), 2)
        FROM products AS peer
        WHERE peer.category_id = p.category_id
          AND peer.is_active = TRUE
    ) AS category_average_price
FROM products AS p
WHERE p.is_active = TRUE
  AND p.category_id IS NOT NULL
  AND p.unit_price > (
      SELECT AVG(peer.unit_price)
      FROM products AS peer
      WHERE peer.category_id = p.category_id
        AND peer.is_active = TRUE
  )
ORDER BY p.category_id, p.unit_price DESC, p.product_id;
```

### 07. Orders worth more than the average order

Calculate each order total from its discounted line items, calculate the average of those totals, and return orders above it.

**Expected columns:** `order_id`, `order_date`, `order_total`, `average_order_total`  
**Practice focus:** derived tables and nested aggregation

**Answer**

```sql
SELECT
    o.order_id,
    o.order_date,
    totals.order_total,
    (
        SELECT ROUND(AVG(all_totals.order_total), 2)
        FROM (
            SELECT
                oi.order_id,
                SUM(
                    oi.quantity * oi.unit_price
                    * (1 - COALESCE(oi.discount_pct, 0) / 100)
                ) AS order_total
            FROM order_items AS oi
            GROUP BY oi.order_id
        ) AS all_totals
    ) AS average_order_total
FROM online_orders AS o
INNER JOIN (
    SELECT
        oi.order_id,
        ROUND(SUM(
            oi.quantity * oi.unit_price
            * (1 - COALESCE(oi.discount_pct, 0) / 100)
        ), 2) AS order_total
    FROM order_items AS oi
    GROUP BY oi.order_id
) AS totals
    ON totals.order_id = o.order_id
WHERE totals.order_total > (
    SELECT AVG(all_totals.order_total)
    FROM (
        SELECT
            oi.order_id,
            SUM(
                oi.quantity * oi.unit_price
                * (1 - COALESCE(oi.discount_pct, 0) / 100)
            ) AS order_total
        FROM order_items AS oi
        GROUP BY oi.order_id
    ) AS all_totals
)
ORDER BY totals.order_total DESC, o.order_id;
```

### 08. Customers whose spending is above average

Calculate completed lifetime spend per purchasing customer, then return customers above the average of those customer totals.

**Expected columns:** `customer_id`, `full_name`, `lifetime_spend`, `average_customer_spend`  
**Practice focus:** aggregation over a derived table

**Answer**

```sql
SELECT
    c.customer_id,
    c.full_name,
    spending.lifetime_spend,
    (
        SELECT ROUND(AVG(all_spending.lifetime_spend), 2)
        FROM (
            SELECT
                o.customer_id,
                SUM(o.total_amount) AS lifetime_spend
            FROM online_orders AS o
            WHERE o.status = 'Completed'
            GROUP BY o.customer_id
        ) AS all_spending
    ) AS average_customer_spend
FROM customers AS c
INNER JOIN (
    SELECT
        o.customer_id,
        SUM(o.total_amount) AS lifetime_spend
    FROM online_orders AS o
    WHERE o.status = 'Completed'
    GROUP BY o.customer_id
) AS spending
    ON spending.customer_id = c.customer_id
WHERE spending.lifetime_spend > (
    SELECT AVG(all_spending.lifetime_spend)
    FROM (
        SELECT
            o.customer_id,
            SUM(o.total_amount) AS lifetime_spend
        FROM online_orders AS o
        WHERE o.status = 'Completed'
        GROUP BY o.customer_id
    ) AS all_spending
)
ORDER BY spending.lifetime_spend DESC, c.customer_id;
```

### 09. Most expensive product in each category

Return the highest-priced active product in every category. Preserve ties.

**Expected columns:** `category_id`, `product_id`, `product_name`, `unit_price`  
**Practice focus:** correlated `MAX` subquery

**Answer**

```sql
SELECT
    p.category_id,
    p.product_id,
    p.product_name,
    p.unit_price
FROM products AS p
WHERE p.is_active = TRUE
  AND p.category_id IS NOT NULL
  AND p.unit_price = (
      SELECT MAX(peer.unit_price)
      FROM products AS peer
      WHERE peer.category_id = p.category_id
        AND peer.is_active = TRUE
  )
ORDER BY p.category_id, p.product_id;
```

### 10. Orders above each customer's normal spend

Return completed orders larger than that customer's average completed order value. Exclude the current order from its comparison average.

**Expected columns:** `order_id`, `customer_id`, `total_amount`, `customer_other_order_average`  
**Practice focus:** correlated comparison

**Answer**

```sql
SELECT
    o.order_id,
    o.customer_id,
    o.total_amount,
    (
        SELECT ROUND(AVG(other_order.total_amount), 2)
        FROM online_orders AS other_order
        WHERE other_order.customer_id = o.customer_id
          AND other_order.status = 'Completed'
          AND other_order.order_id <> o.order_id
    ) AS customer_other_order_average
FROM online_orders AS o
WHERE o.status = 'Completed'
  AND o.total_amount > (
      SELECT AVG(other_order.total_amount)
      FROM online_orders AS other_order
      WHERE other_order.customer_id = o.customer_id
        AND other_order.status = 'Completed'
        AND other_order.order_id <> o.order_id
  )
ORDER BY o.customer_id, o.total_amount DESC, o.order_id;
```

### 11. Products more expensive than any drinkware item

Return active products outside `Coffee and Drinkware` whose price is higher than at least one active product in that category.

**Expected columns:** `product_id`, `product_name`, `category_id`, `unit_price`  
**Practice focus:** `> ANY`

**Answer**

```sql
SELECT
    p.product_id,
    p.product_name,
    p.category_id,
    p.unit_price
FROM products AS p
WHERE p.is_active = TRUE
  AND p.category_id IS DISTINCT FROM (
      SELECT c.category_id
      FROM categories AS c
      WHERE c.category_name = 'Coffee and Drinkware'
  )
  AND p.unit_price > ANY (
      SELECT drinkware.unit_price
      FROM products AS drinkware
      INNER JOIN categories AS c
          ON c.category_id = drinkware.category_id
      WHERE c.category_name = 'Coffee and Drinkware'
        AND drinkware.is_active = TRUE
  )
ORDER BY p.unit_price DESC, p.product_id;
```

### 12. Products more expensive than all drinkware items

Return active products outside `Coffee and Drinkware` priced above every active product in that category. Add a SQL comment about empty-set behavior.

**Expected columns:** `product_id`, `product_name`, `category_id`, `unit_price`  
**Practice focus:** `> ALL`

**Answer**

```sql
-- In PostgreSQL, > ALL (an empty result set) evaluates to TRUE.
SELECT
    p.product_id,
    p.product_name,
    p.category_id,
    p.unit_price
FROM products AS p
WHERE p.is_active = TRUE
  AND p.category_id IS DISTINCT FROM (
      SELECT c.category_id
      FROM categories AS c
      WHERE c.category_name = 'Coffee and Drinkware'
  )
  AND p.unit_price > ALL (
      SELECT drinkware.unit_price
      FROM products AS drinkware
      INNER JOIN categories AS c
          ON c.category_id = drinkware.category_id
      WHERE c.category_name = 'Coffee and Drinkware'
        AND drinkware.is_active = TRUE
  )
ORDER BY p.unit_price DESC, p.product_id;
```

### 13. Employees above their department average

Count completed orders handled by every employee, including zero. Exclude unassigned employees, then return people whose count is above their department's average employee count.

**Expected columns:** `employee_id`, `employee_name`, `department_id`, `completed_order_count`, `department_average_count`  
**Practice focus:** nested derived tables and correlated comparison

**Answer**

```sql
SELECT
    employee_counts.employee_id,
    employee_counts.employee_name,
    employee_counts.department_id,
    employee_counts.completed_order_count,
    (
        SELECT ROUND(AVG(peer_counts.completed_order_count), 2)
        FROM (
            SELECT
                peer.employee_id,
                peer.department_id,
                COUNT(peer_order.order_id) AS completed_order_count
            FROM employees AS peer
            LEFT JOIN online_orders AS peer_order
                ON peer_order.employee_id = peer.employee_id
               AND peer_order.status = 'Completed'
            GROUP BY peer.employee_id, peer.department_id
        ) AS peer_counts
        WHERE peer_counts.department_id = employee_counts.department_id
    ) AS department_average_count
FROM (
    SELECT
        e.employee_id,
        e.full_name AS employee_name,
        e.department_id,
        COUNT(o.order_id) AS completed_order_count
    FROM employees AS e
    LEFT JOIN online_orders AS o
        ON o.employee_id = e.employee_id
       AND o.status = 'Completed'
    GROUP BY e.employee_id, e.full_name, e.department_id
) AS employee_counts
WHERE employee_counts.department_id IS NOT NULL
  AND employee_counts.completed_order_count > (
      SELECT AVG(peer_counts.completed_order_count)
      FROM (
          SELECT
              peer.employee_id,
              peer.department_id,
              COUNT(peer_order.order_id) AS completed_order_count
          FROM employees AS peer
          LEFT JOIN online_orders AS peer_order
              ON peer_order.employee_id = peer.employee_id
             AND peer_order.status = 'Completed'
          GROUP BY peer.employee_id, peer.department_id
      ) AS peer_counts
      WHERE peer_counts.department_id = employee_counts.department_id
  )
ORDER BY employee_counts.department_id,
         employee_counts.completed_order_count DESC,
         employee_counts.employee_id;
```

### 14. Products purchased by every completed-order customer in Austin

Find products purchased by every Austin customer who has at least one completed online order. Do not hard-code the qualifying customer count.

**Expected columns:** `product_id`, `product_name`  
**Practice focus:** double `NOT EXISTS`

**Answer**

```sql
SELECT
    p.product_id,
    p.product_name
FROM products AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM customers AS c
    WHERE c.city = 'Austin'
      AND EXISTS (
        SELECT 1
        FROM online_orders AS qualifying_order
        WHERE qualifying_order.customer_id = c.customer_id
          AND qualifying_order.status = 'Completed'
    )
      AND NOT EXISTS (
          SELECT 1
          FROM online_orders AS purchased_order
          INNER JOIN order_items AS oi
              ON oi.order_id = purchased_order.order_id
          WHERE purchased_order.customer_id = c.customer_id
            AND purchased_order.status = 'Completed'
            AND oi.product_id = p.product_id
      )
)
ORDER BY p.product_id;
```

### 15. Customers who bought every affordable drinkware product

Return customers who bought every active `Coffee and Drinkware` product priced below $25 in completed online orders. Add a comment explaining empty-set behavior.

**Expected columns:** `customer_id`, `full_name`  
**Practice focus:** relational division with nested `NOT EXISTS`

**Answer**

```sql
-- If there are no active drinkware products below $25, every customer
-- qualifies because there is no required product that anyone is missing.
SELECT
    c.customer_id,
    c.full_name
FROM customers AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM products AS required_product
    INNER JOIN categories AS category
        ON category.category_id = required_product.category_id
    WHERE category.category_name = 'Coffee and Drinkware'
      AND required_product.is_active = TRUE
      AND required_product.unit_price < 25
      AND NOT EXISTS (
          SELECT 1
          FROM online_orders AS o
          INNER JOIN order_items AS oi
              ON oi.order_id = o.order_id
          WHERE o.customer_id = c.customer_id
            AND o.status = 'Completed'
            AND oi.product_id = required_product.product_id
      )
)
ORDER BY c.customer_id;
```


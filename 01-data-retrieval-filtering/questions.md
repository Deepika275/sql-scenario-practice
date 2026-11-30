# Data Retrieval and Filtering — 15 Scenarios

These questions use one table at a time so you can focus on `SELECT`, filtering, sorting, expressions, and result shaping.

### 01. Browse the active catalog

The merchandising team needs a simple list of products currently available for sale. Return only active products, with the least expensive products first.

**Expected columns:** `product_id`, `product_name`, `unit_price`

**Answer:**
```sql
SELECT
    product_id,
    product_name,
    unit_price
FROM products
WHERE is_active = TRUE
ORDER BY unit_price ASC, product_id ASC;
```

### 02. Find products that need restocking

The warehouse replenishes any active product with fewer than 15 units remaining. List those products from lowest to highest stock level.

**Expected columns:** `product_id`, `product_name`, `stock_quantity`

**Answer:**
```sql
SELECT
    product_id,
    product_name,
    stock_quantity
FROM products
WHERE is_active = TRUE
  AND stock_quantity < 15
ORDER BY stock_quantity ASC, product_id ASC;
```

### 03. Build a regional customer list

A regional promotion will be sent to active customers in Texas, Oklahoma, or Louisiana. Sort by state and then customer name.

**Expected columns:** `customer_id`, `full_name`, `email`, `state`

**Answer:**
```sql
SELECT
    customer_id,
    full_name,
    email,
    state
FROM customers
WHERE customer_status = 'Active'
  AND state IN ('TX', 'OK', 'LA')
ORDER BY state ASC, full_name ASC, customer_id ASC;
```

### 04. Locate customers using Gmail

Marketing wants to review customer accounts whose email address ends in `@gmail.com`. Make the match case-insensitive.

**Expected columns:** `customer_id`, `full_name`, `email`

**Answer:**
```sql
SELECT
    customer_id,
    full_name,
    email
FROM customers
WHERE email ILIKE '%@gmail.com'
ORDER BY customer_id ASC;
```

### 05. Review orders in the reporting window

Customer Support needs online orders placed from `2026-11-01` through `2026-11-30`, inclusive. Show the newest orders first.

**Expected columns:** `order_id`, `customer_id`, `order_date`, `status`, `total_amount`

**Answer:**
```sql
SELECT
    order_id,
    customer_id,
    order_date,
    status,
    total_amount
FROM online_orders
WHERE order_date BETWEEN DATE '2026-11-01' AND DATE '2026-11-30'
ORDER BY order_date DESC, order_id DESC;
```

### 06. Identify orders waiting to ship

Find online orders whose status is `Paid` but whose `shipped_date` is missing. Put the oldest order first.

**Expected columns:** `order_id`, `customer_id`, `order_date`, `total_amount`

**Answer:**
```sql
SELECT
    order_id,
    customer_id,
    order_date,
    total_amount
FROM online_orders
WHERE status = 'Paid'
  AND shipped_date IS NULL
ORDER BY order_date ASC, order_id ASC;
```

### 07. List customer locations

Create an alphabetical list of unique city and state combinations represented in `customers`.

**Expected columns:** `city`, `state`

**Answer:**
```sql
SELECT DISTINCT
    city,
    state
FROM customers
ORDER BY city ASC, state ASC;
```

### 08. Calculate line-item totals

For every order item, calculate its value before discount and its final value after applying `discount_pct`. Round the final value to two decimal places.

**Expected columns:** `order_item_id`, `order_id`, `gross_amount`, `net_amount`

**Answer:**
```sql
SELECT
    order_item_id,
    order_id,
    quantity * unit_price AS gross_amount,
    ROUND(
        quantity * unit_price * (1 - discount_pct / 100),
        2
    ) AS net_amount
FROM order_items
ORDER BY order_item_id ASC;
```

### 09. Label inventory levels

Assign each product an inventory label: `Out of stock` for 0 units, `Low stock` for 1–14 units, and `In stock` for 15 or more. Sort from lowest to highest quantity.

**Expected columns:** `product_id`, `product_name`, `stock_quantity`, `inventory_status`

**Answer:**
```sql
SELECT
    product_id,
    product_name,
    stock_quantity,
    CASE
        WHEN stock_quantity = 0 THEN 'Out of stock'
        WHEN stock_quantity BETWEEN 1 AND 14 THEN 'Low stock'
        ELSE 'In stock'
    END AS inventory_status
FROM products
ORDER BY stock_quantity ASC, product_id ASC;
```

### 10. Create display-friendly customer names

Return each active customer with their name in uppercase and a location label formatted as `City, ST`. Sort by the original full name.

**Expected columns:** `customer_id`, `display_name`, `location`

**Answer:**
```sql
SELECT
    customer_id,
    UPPER(full_name) AS display_name,
    CONCAT(city, ', ', state) AS location
FROM customers
WHERE customer_status = 'Active'
ORDER BY full_name ASC, customer_id ASC;
```

### 11. Review recently launched products

Find products launched during calendar year 2025. Include active and inactive products and show the newest launch first.

**Expected columns:** `product_id`, `product_name`, `launched_at`, `is_active`

**Answer:**
```sql
SELECT
    product_id,
    product_name,
    launched_at,
    is_active
FROM products
WHERE launched_at >= DATE '2025-01-01'
  AND launched_at < DATE '2026-01-01'
ORDER BY launched_at DESC, product_id DESC;
```

### 12. Exclude closed order outcomes

Return online orders that are not `Completed`, `Cancelled`, or `Refunded`. Use a filter that makes the excluded statuses easy to read.

**Expected columns:** `order_id`, `customer_id`, `order_date`, `status`

**Answer:**
```sql
SELECT
    order_id,
    customer_id,
    order_date,
    status
FROM online_orders
WHERE status NOT IN ('Completed', 'Cancelled', 'Refunded')
ORDER BY order_date ASC, order_id ASC;
```

### 13. Create a customer-support sample

Return the five earliest customer accounts. If two customers share a signup date, use `customer_id` as the tie-breaker.

**Expected columns:** `customer_id`, `full_name`, `signup_date`

**Answer:**
```sql
SELECT
    customer_id,
    full_name,
    signup_date
FROM customers
ORDER BY signup_date ASC, customer_id ASC
LIMIT 5;
```

### 14. Find high-value orders

Finance reviews online orders worth between $100 and $500, inclusive. Return the highest-value order first.

**Expected columns:** `order_id`, `customer_id`, `order_date`, `total_amount`

**Answer:**
```sql
SELECT
    order_id,
    customer_id,
    order_date,
    total_amount
FROM online_orders
WHERE total_amount BETWEEN 100 AND 500
ORDER BY total_amount DESC, order_id ASC;
```

### 15. Rank products by inventory value

Calculate `unit_price * stock_quantity` for each active product and return the five products with the highest current inventory value.

**Expected columns:** `product_id`, `product_name`, `inventory_value`

**Answer:**
```sql
SELECT
    product_id,
    product_name,
    unit_price * stock_quantity AS inventory_value
FROM products
WHERE is_active = TRUE
ORDER BY inventory_value DESC, product_id ASC
LIMIT 5;
```


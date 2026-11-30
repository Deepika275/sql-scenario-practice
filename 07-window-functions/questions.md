# Window Functions — 15 Scenarios

Unless a question says otherwise, count only completed online orders. Use deterministic ordering whenever rows can tie.

### 01. Number each customer's orders

Assign a sequence number to each customer's online orders, starting at 1 and ordering by `order_date`, then `order_id`.

**Expected columns:** `customer_id`, `order_id`, `order_date`, `order_number`  
**Practice focus:** `ROW_NUMBER()`

**Answer:**

```sql
SELECT
    customer_id,
    order_id,
    order_date,
    ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY order_date, order_id
    ) AS order_number
FROM online_orders
WHERE status = 'Completed'
ORDER BY customer_id, order_number;
```

### 02. Show a running sales total

Summarize completed revenue by day, then show cumulative revenue through each date.

**Expected columns:** `sales_date`, `daily_revenue`, `running_revenue`  
**Practice focus:** `SUM() OVER`

**Answer:**

```sql
WITH daily_sales AS (
    SELECT
        order_date AS sales_date,
        SUM(total_amount) AS daily_revenue
    FROM online_orders
    WHERE status = 'Completed'
    GROUP BY order_date
)
SELECT
    sales_date,
    daily_revenue,
    SUM(daily_revenue) OVER (
        ORDER BY sales_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_revenue
FROM daily_sales
ORDER BY sales_date;
```

### 03. Compare each order with the customer average

Show every completed order beside that customer's average completed-order value and the difference between them.

**Expected columns:** `customer_id`, `order_id`, `order_date`, `total_amount`, `customer_avg_order_value`, `difference_from_average`  
**Practice focus:** `AVG() OVER`

**Answer:**

```sql
SELECT
    customer_id,
    order_id,
    order_date,
    total_amount,
    ROUND(AVG(total_amount) OVER (PARTITION BY customer_id), 2)
        AS customer_avg_order_value,
    ROUND(
        total_amount - AVG(total_amount) OVER (PARTITION BY customer_id),
        2
    ) AS difference_from_average
FROM online_orders
WHERE status = 'Completed'
ORDER BY customer_id, order_date, order_id;
```

### 04. Find time since the previous order

For each completed order, show the customer's previous order date and days since it. The first order should have no prior date.

**Expected columns:** `customer_id`, `order_id`, `order_date`, `previous_order_date`, `days_since_previous_order`  
**Practice focus:** `LAG()`

**Answer:**

```sql
WITH order_history AS (
    SELECT
        customer_id,
        order_id,
        order_date,
        LAG(order_date) OVER (
            PARTITION BY customer_id
            ORDER BY order_date, order_id
        ) AS previous_order_date
    FROM online_orders
    WHERE status = 'Completed'
)
SELECT
    customer_id,
    order_id,
    order_date,
    previous_order_date,
    order_date - previous_order_date AS days_since_previous_order
FROM order_history
ORDER BY customer_id, order_date, order_id;
```

### 05. Measure month-over-month revenue change

Summarize completed revenue by month, then calculate the amount and percentage change from the previous month. Handle the first month and zero safely.

**Expected columns:** `sales_month`, `monthly_revenue`, `previous_month_revenue`, `revenue_change`, `percentage_change`  
**Practice focus:** aggregate-then-window pattern

**Answer:**

```sql
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_date)::date AS sales_month,
        SUM(total_amount) AS monthly_revenue
    FROM online_orders
    WHERE status = 'Completed'
    GROUP BY DATE_TRUNC('month', order_date)::date
),
with_previous AS (
    SELECT
        sales_month,
        monthly_revenue,
        LAG(monthly_revenue) OVER (ORDER BY sales_month)
            AS previous_month_revenue
    FROM monthly_sales
)
SELECT
    sales_month,
    monthly_revenue,
    previous_month_revenue,
    monthly_revenue - previous_month_revenue AS revenue_change,
    ROUND(
        100.0 * (monthly_revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0),
        2
    ) AS percentage_change
FROM with_previous
ORDER BY sales_month;
```

### 06. Find the top three products in each category

Calculate completed-order revenue per product and return the top three revenue ranks in each category. Ties share a rank.

**Expected columns:** `category_name`, `product_id`, `product_name`, `product_revenue`, `revenue_rank`  
**Practice focus:** `DENSE_RANK()`

**Answer:**

```sql
WITH product_sales AS (
    SELECT
        p.category_id,
        p.product_id,
        p.product_name,
        ROUND(SUM(
            oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)
        ), 2) AS product_revenue
    FROM products p
    JOIN order_items oi ON oi.product_id = p.product_id
    JOIN online_orders o ON o.order_id = oi.order_id
    WHERE o.status = 'Completed'
    GROUP BY p.category_id, p.product_id, p.product_name
),
ranked_products AS (
    SELECT
        ps.*,
        DENSE_RANK() OVER (
            PARTITION BY category_id
            ORDER BY product_revenue DESC
        ) AS revenue_rank
    FROM product_sales ps
)
SELECT
    c.category_name,
    rp.product_id,
    rp.product_name,
    rp.product_revenue,
    rp.revenue_rank
FROM ranked_products rp
JOIN categories c ON c.category_id = rp.category_id
WHERE rp.revenue_rank <= 3
ORDER BY c.category_name, rp.revenue_rank, rp.product_id;
```

### 07. Rank customers by lifetime spend

Create a customer leaderboard from completed online revenue. Equal spend shares a rank, with gaps after ties.

**Expected columns:** `customer_id`, `full_name`, `lifetime_spend`, `spend_rank`  
**Practice focus:** `RANK()`

**Answer:**

```sql
WITH customer_spend AS (
    SELECT
        c.customer_id,
        c.full_name,
        SUM(o.total_amount) AS lifetime_spend
    FROM customers c
    JOIN online_orders o ON o.customer_id = c.customer_id
    WHERE o.status = 'Completed'
    GROUP BY c.customer_id, c.full_name
)
SELECT
    customer_id,
    full_name,
    lifetime_spend,
    RANK() OVER (ORDER BY lifetime_spend DESC) AS spend_rank
FROM customer_spend
ORDER BY spend_rank, customer_id;
```

### 08. Calculate each order's share of monthly revenue

Show each completed order's value, its month's total revenue, and its percentage contribution to that month.

**Expected columns:** `order_id`, `order_date`, `sales_month`, `total_amount`, `monthly_revenue`, `monthly_revenue_percentage`  
**Practice focus:** partitioned `SUM()`

**Answer:**

```sql
WITH order_shares AS (
    SELECT
        order_id,
        order_date,
        DATE_TRUNC('month', order_date)::date AS sales_month,
        total_amount,
        SUM(total_amount) OVER (
            PARTITION BY DATE_TRUNC('month', order_date)
        ) AS monthly_revenue
    FROM online_orders
    WHERE status = 'Completed'
)
SELECT
    order_id,
    order_date,
    sales_month,
    total_amount,
    monthly_revenue,
    ROUND(100.0 * total_amount / NULLIF(monthly_revenue, 0), 2)
        AS monthly_revenue_percentage
FROM order_shares
ORDER BY sales_month, order_date, order_id;
```

### 09. Create a seven-day moving sales average

Generate a complete calendar from the first through last sales date, fill no-sale dates with zero revenue, then average the current calendar date and previous six dates.

**Expected columns:** `sales_date`, `daily_revenue`, `seven_day_moving_average`  
**Practice focus:** `ROWS BETWEEN 6 PRECEDING AND CURRENT ROW`

**Answer:**

```sql
WITH bounds AS (
    SELECT MIN(order_date) AS first_date, MAX(order_date) AS last_date
    FROM online_orders
    WHERE status = 'Completed'
),
calendar AS (
    SELECT GENERATE_SERIES(first_date, last_date, INTERVAL '1 day')::date
        AS sales_date
    FROM bounds
),
daily_sales AS (
    SELECT order_date AS sales_date, SUM(total_amount) AS daily_revenue
    FROM online_orders
    WHERE status = 'Completed'
    GROUP BY order_date
),
complete_days AS (
    SELECT
        c.sales_date,
        COALESCE(d.daily_revenue, 0) AS daily_revenue
    FROM calendar c
    LEFT JOIN daily_sales d ON d.sales_date = c.sales_date
)
SELECT
    sales_date,
    daily_revenue,
    ROUND(AVG(daily_revenue) OVER (
        ORDER BY sales_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ), 2) AS seven_day_moving_average
FROM complete_days
ORDER BY sales_date;
```

### 10. Show first and latest purchase values

Display every completed order beside the value of that customer's first and latest completed orders. Make the full-partition frame explicit.

**Expected columns:** `customer_id`, `order_id`, `order_date`, `total_amount`, `first_order_value`, `latest_order_value`  
**Practice focus:** `FIRST_VALUE()` and `LAST_VALUE()`

**Answer:**

```sql
SELECT
    customer_id,
    order_id,
    order_date,
    total_amount,
    FIRST_VALUE(total_amount) OVER (
        PARTITION BY customer_id
        ORDER BY order_date, order_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS first_order_value,
    LAST_VALUE(total_amount) OVER (
        PARTITION BY customer_id
        ORDER BY order_date, order_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS latest_order_value
FROM online_orders
WHERE status = 'Completed'
ORDER BY customer_id, order_date, order_id;
```

### 11. Segment customers into spending quartiles

Calculate completed lifetime spend and assign purchasing customers to four similarly sized groups, with quartile 1 containing the highest spenders.

**Expected columns:** `customer_id`, `full_name`, `lifetime_spend`, `spending_quartile`  
**Practice focus:** `NTILE(4)`

**Answer:**

```sql
WITH customer_spend AS (
    SELECT
        c.customer_id,
        c.full_name,
        SUM(o.total_amount) AS lifetime_spend
    FROM customers c
    JOIN online_orders o ON o.customer_id = c.customer_id
    WHERE o.status = 'Completed'
    GROUP BY c.customer_id, c.full_name
)
SELECT
    customer_id,
    full_name,
    lifetime_spend,
    NTILE(4) OVER (
        ORDER BY lifetime_spend DESC, customer_id
    ) AS spending_quartile
FROM customer_spend
ORDER BY spending_quartile, lifetime_spend DESC, customer_id;
```

### 12. Build a monthly employee leaderboard

Calculate completed revenue handled by each employee each month, then rank employees separately within every month.

**Expected columns:** `sales_month`, `employee_id`, `employee_name`, `employee_revenue`, `monthly_rank`  
**Practice focus:** ranking within monthly partitions

**Answer:**

```sql
WITH employee_sales AS (
    SELECT
        DATE_TRUNC('month', o.order_date)::date AS sales_month,
        e.employee_id,
        e.full_name AS employee_name,
        SUM(o.total_amount) AS employee_revenue
    FROM online_orders o
    JOIN employees e ON e.employee_id = o.employee_id
    WHERE o.status = 'Completed'
    GROUP BY
        DATE_TRUNC('month', o.order_date)::date,
        e.employee_id,
        e.full_name
),
ranked AS (
    SELECT
        employee_sales.*,
        DENSE_RANK() OVER (
            PARTITION BY sales_month
            ORDER BY employee_revenue DESC
        ) AS monthly_rank
    FROM employee_sales
)
SELECT
    sales_month,
    employee_id,
    employee_name,
    employee_revenue,
    monthly_rank
FROM ranked
ORDER BY sales_month, monthly_rank, employee_id;
```

### 13. Identify orders in the top 10 percent

Use `CUME_DIST()` ordered by value descending and return completed orders whose cumulative distribution is at most 0.10. Keep all ties at the boundary.

**Expected columns:** `order_id`, `customer_id`, `order_date`, `total_amount`, `distribution_position`  
**Practice focus:** `CUME_DIST()` and distribution boundaries

**Answer:**

```sql
WITH distributed_orders AS (
    SELECT
        order_id,
        customer_id,
        order_date,
        total_amount,
        CUME_DIST() OVER (ORDER BY total_amount DESC) AS distribution_position
    FROM online_orders
    WHERE status = 'Completed'
)
SELECT
    order_id,
    customer_id,
    order_date,
    total_amount,
    distribution_position
FROM distributed_orders
WHERE distribution_position <= 0.10
ORDER BY total_amount DESC, order_id;
```

### 14. Find consecutive monthly purchase streaks

Reduce orders to one row per customer and month, group consecutive months into streaks, and return streaks lasting at least three months.

**Expected columns:** `customer_id`, `streak_start_month`, `streak_end_month`, `months_in_streak`  
**Practice focus:** `ROW_NUMBER()` and gaps-and-islands

**Answer:**

```sql
WITH purchase_months AS (
    SELECT DISTINCT
        customer_id,
        DATE_TRUNC('month', order_date)::date AS purchase_month
    FROM online_orders
    WHERE status = 'Completed'
),
numbered AS (
    SELECT
        customer_id,
        purchase_month,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY purchase_month
        ) AS month_number
    FROM purchase_months
),
islands AS (
    SELECT
        customer_id,
        purchase_month,
        purchase_month - (month_number * INTERVAL '1 month') AS streak_group
    FROM numbered
)
SELECT
    customer_id,
    MIN(purchase_month) AS streak_start_month,
    MAX(purchase_month) AS streak_end_month,
    COUNT(*) AS months_in_streak
FROM islands
GROUP BY customer_id, streak_group
HAVING COUNT(*) >= 3
ORDER BY customer_id, streak_start_month;
```

### 15. Find the smallest group producing 80% of revenue

Rank customers by spend, calculate cumulative revenue and percentage, and identify the smallest leading group needed to reach at least 80%.

**Expected columns:** `customer_id`, `full_name`, `lifetime_spend`, `spend_rank`, `cumulative_revenue`, `cumulative_revenue_percentage`  
**Practice focus:** running totals and whole-result totals

**Answer:**

```sql
WITH customer_spend AS (
    SELECT
        c.customer_id,
        c.full_name,
        SUM(o.total_amount) AS lifetime_spend
    FROM customers c
    JOIN online_orders o ON o.customer_id = c.customer_id
    WHERE o.status = 'Completed'
    GROUP BY c.customer_id, c.full_name
),
ranked AS (
    SELECT
        customer_spend.*,
        RANK() OVER (ORDER BY lifetime_spend DESC) AS spend_rank,
        ROW_NUMBER() OVER (
            ORDER BY lifetime_spend DESC, customer_id
        ) AS spend_position,
        SUM(lifetime_spend) OVER (
            ORDER BY lifetime_spend DESC, customer_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_revenue,
        SUM(lifetime_spend) OVER () AS total_revenue
    FROM customer_spend
),
scored AS (
    SELECT
        ranked.*,
        ROUND(100.0 * cumulative_revenue / NULLIF(total_revenue, 0), 2)
            AS cumulative_revenue_percentage
    FROM ranked
),
cutoff AS (
    SELECT MIN(spend_position) AS final_position
    FROM scored
    WHERE cumulative_revenue >= 0.80 * total_revenue
)
SELECT
    s.customer_id,
    s.full_name,
    s.lifetime_spend,
    s.spend_rank,
    s.cumulative_revenue,
    s.cumulative_revenue_percentage
FROM scored s
CROSS JOIN cutoff c
WHERE s.spend_position <= c.final_position
ORDER BY s.spend_position;
```


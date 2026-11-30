# Common Table Expressions (CTEs) — 15 Scenarios

Use PostgreSQL CTEs to make multi-stage queries readable and to solve recursive hierarchy problems.

### 01. Create a clean completed-orders dataset

Use a CTE to isolate completed orders from 2026, then return them newest first.

**Expected columns:** `order_id`, `customer_id`, `employee_id`, `order_date`, `total_amount`  
**Practice focus:** basic CTE syntax

**Answer**

```sql
WITH completed_orders_2026 AS (
    SELECT order_id, customer_id, employee_id, order_date, total_amount
    FROM online_orders
    WHERE status = 'Completed'
      AND order_date >= DATE '2026-01-01'
      AND order_date < DATE '2027-01-01'
)
SELECT order_id, customer_id, employee_id, order_date, total_amount
FROM completed_orders_2026
ORDER BY order_date DESC, order_id DESC;
```

### 02. Find customers above average lifetime spend

Calculate completed lifetime spend per purchasing customer in one CTE. Return customers above the average of those totals.

**Expected columns:** `customer_id`, `full_name`, `lifetime_spend`  
**Practice focus:** reusing an aggregate CTE

**Answer**

```sql
WITH customer_spend AS (
    SELECT customer_id, SUM(total_amount) AS lifetime_spend
    FROM online_orders
    WHERE status = 'Completed'
    GROUP BY customer_id
)
SELECT cs.customer_id, c.full_name, cs.lifetime_spend
FROM customer_spend AS cs
JOIN customers AS c
  ON c.customer_id = cs.customer_id
WHERE cs.lifetime_spend > (
    SELECT AVG(lifetime_spend)
    FROM customer_spend
)
ORDER BY cs.lifetime_spend DESC, cs.customer_id;
```

### 03. Build product revenue in stages

First calculate discounted line values from completed orders, then summarize by product, then add product and category details.

**Expected columns:** `product_id`, `product_name`, `category_name`, `units_sold`, `product_revenue`  
**Practice focus:** multiple CTEs and staged aggregation

**Answer**

```sql
WITH discounted_lines AS (
    SELECT
        oi.product_id,
        oi.quantity,
        oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100) AS line_revenue
    FROM order_items AS oi
    JOIN online_orders AS o
      ON o.order_id = oi.order_id
    WHERE o.status = 'Completed'
),
product_sales AS (
    SELECT
        product_id,
        SUM(quantity) AS units_sold,
        ROUND(SUM(line_revenue), 2) AS product_revenue
    FROM discounted_lines
    GROUP BY product_id
)
SELECT
    ps.product_id,
    p.product_name,
    c.category_name,
    ps.units_sold,
    ps.product_revenue
FROM product_sales AS ps
JOIN products AS p
  ON p.product_id = ps.product_id
LEFT JOIN categories AS c
  ON c.category_id = p.category_id
ORDER BY ps.product_revenue DESC, ps.product_id;
```

### 04. Identify orders above each customer's average

Prepare completed orders in one CTE and customer averages in another. Return only orders above the matching customer average.

**Expected columns:** `customer_id`, `order_id`, `order_date`, `total_amount`, `customer_avg_order_value`, `amount_above_average`  
**Practice focus:** joining CTEs

**Answer**

```sql
WITH completed_orders AS (
    SELECT order_id, customer_id, order_date, total_amount
    FROM online_orders
    WHERE status = 'Completed'
),
customer_averages AS (
    SELECT customer_id, AVG(total_amount) AS customer_avg_order_value
    FROM completed_orders
    GROUP BY customer_id
)
SELECT
    o.customer_id,
    o.order_id,
    o.order_date,
    o.total_amount,
    ROUND(a.customer_avg_order_value, 2) AS customer_avg_order_value,
    ROUND(o.total_amount - a.customer_avg_order_value, 2) AS amount_above_average
FROM completed_orders AS o
JOIN customer_averages AS a
  ON a.customer_id = o.customer_id
WHERE o.total_amount > a.customer_avg_order_value
ORDER BY o.customer_id, o.order_date, o.order_id;
```

### 05. Find repeat customers by month

Reduce completed orders to one row per customer and calendar month, then return customers active in at least three distinct months.

**Expected columns:** `customer_id`, `full_name`, `first_purchase_month`, `latest_purchase_month`, `active_purchase_months`  
**Practice focus:** deduplication and multi-stage aggregation

**Answer**

```sql
WITH customer_months AS (
    SELECT DISTINCT
        customer_id,
        date_trunc('month', order_date)::date AS purchase_month
    FROM online_orders
    WHERE status = 'Completed'
),
customer_activity AS (
    SELECT
        customer_id,
        MIN(purchase_month) AS first_purchase_month,
        MAX(purchase_month) AS latest_purchase_month,
        COUNT(*) AS active_purchase_months
    FROM customer_months
    GROUP BY customer_id
    HAVING COUNT(*) >= 3
)
SELECT
    ca.customer_id,
    c.full_name,
    ca.first_purchase_month,
    ca.latest_purchase_month,
    ca.active_purchase_months
FROM customer_activity AS ca
JOIN customers AS c
  ON c.customer_id = ca.customer_id
ORDER BY ca.active_purchase_months DESC, ca.customer_id;
```

### 06. Create a category performance pipeline

Calculate net line revenue from completed orders, summarize by product, then by category. Return units, products sold, category revenue, and average revenue per sold product.

**Expected columns:** `category_id`, `category_name`, `units_sold`, `products_sold`, `category_revenue`, `avg_revenue_per_product`  
**Practice focus:** chained CTEs at different grains

**Answer**

```sql
WITH net_lines AS (
    SELECT
        oi.product_id,
        oi.quantity,
        oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100) AS line_revenue
    FROM order_items AS oi
    JOIN online_orders AS o
      ON o.order_id = oi.order_id
    WHERE o.status = 'Completed'
),
product_performance AS (
    SELECT
        product_id,
        SUM(quantity) AS units_sold,
        SUM(line_revenue) AS product_revenue
    FROM net_lines
    GROUP BY product_id
),
category_performance AS (
    SELECT
        p.category_id,
        SUM(pp.units_sold) AS units_sold,
        COUNT(*) AS products_sold,
        SUM(pp.product_revenue) AS category_revenue,
        AVG(pp.product_revenue) AS avg_revenue_per_product
    FROM product_performance AS pp
    JOIN products AS p
      ON p.product_id = pp.product_id
    GROUP BY p.category_id
)
SELECT
    cp.category_id,
    c.category_name,
    cp.units_sold,
    cp.products_sold,
    ROUND(cp.category_revenue, 2) AS category_revenue,
    ROUND(cp.avg_revenue_per_product, 2) AS avg_revenue_per_product
FROM category_performance AS cp
JOIN categories AS c
  ON c.category_id = cp.category_id
ORDER BY cp.category_revenue DESC, cp.category_id;
```

### 07. Compare monthly revenue with targets

Create a `VALUES` CTE with targets of $500 for October 2026 and $700 for November 2026. Calculate actual completed-order revenue and label each month `Met` or `Missed`.

**Expected columns:** `sales_month`, `revenue_target`, `actual_revenue`, `revenue_difference`, `target_status`  
**Practice focus:** `VALUES` inside a CTE

**Answer**

```sql
WITH targets (sales_month, revenue_target) AS (
    VALUES
        (DATE '2026-10-01', 500::numeric),
        (DATE '2026-11-01', 700::numeric)
),
monthly_sales AS (
    SELECT
        date_trunc('month', order_date)::date AS sales_month,
        SUM(total_amount) AS actual_revenue
    FROM online_orders
    WHERE status = 'Completed'
    GROUP BY date_trunc('month', order_date)::date
)
SELECT
    t.sales_month,
    t.revenue_target,
    COALESCE(ms.actual_revenue, 0) AS actual_revenue,
    COALESCE(ms.actual_revenue, 0) - t.revenue_target AS revenue_difference,
    CASE
        WHEN COALESCE(ms.actual_revenue, 0) >= t.revenue_target THEN 'Met'
        ELSE 'Missed'
    END AS target_status
FROM targets AS t
LEFT JOIN monthly_sales AS ms
  ON ms.sales_month = t.sales_month
ORDER BY t.sales_month;
```

### 08. Produce a complete 30-day sales calendar

Use a parameter CTE with report end date `2026-11-30` and a `generate_series` date spine. Show all 30 dates, using zeros when no completed orders occurred.

**Expected columns:** `sales_date`, `order_count`, `daily_revenue`  
**Practice focus:** date spine and `LEFT JOIN`

**Answer**

```sql
WITH params AS (
    SELECT DATE '2026-11-30' AS report_end_date
),
date_spine AS (
    SELECT
        generate_series(
            report_end_date - 29,
            report_end_date,
            INTERVAL '1 day'
        )::date AS sales_date
    FROM params
),
daily_sales AS (
    SELECT
        order_date AS sales_date,
        COUNT(*) AS order_count,
        SUM(total_amount) AS daily_revenue
    FROM online_orders
    WHERE status = 'Completed'
    GROUP BY order_date
)
SELECT
    ds.sales_date,
    COALESCE(s.order_count, 0) AS order_count,
    COALESCE(s.daily_revenue, 0) AS daily_revenue
FROM date_spine AS ds
LEFT JOIN daily_sales AS s
  ON s.sales_date = ds.sales_date
ORDER BY ds.sales_date;
```

### 09. Calculate month-over-month growth

Summarize completed revenue by month in one CTE, then use `LAG()` in another to calculate change and percentage growth safely.

**Expected columns:** `sales_month`, `monthly_revenue`, `previous_month_revenue`, `revenue_change`, `growth_percentage`  
**Practice focus:** CTE plus window function

**Answer**

```sql
WITH month_bounds AS (
    SELECT
        date_trunc('month', MIN(order_date))::date AS first_month,
        date_trunc('month', MAX(order_date))::date AS last_month
    FROM online_orders
    WHERE status = 'Completed'
),
month_spine AS (
    SELECT generate_series(
        first_month,
        last_month,
        INTERVAL '1 month'
    )::date AS sales_month
    FROM month_bounds
),
monthly_sales AS (
    SELECT
        date_trunc('month', order_date)::date AS sales_month,
        SUM(total_amount) AS monthly_revenue
    FROM online_orders
    WHERE status = 'Completed'
    GROUP BY date_trunc('month', order_date)::date
),
complete_months AS (
    SELECT
        ms.sales_month,
        COALESCE(s.monthly_revenue, 0) AS monthly_revenue
    FROM month_spine AS ms
    LEFT JOIN monthly_sales AS s
      ON s.sales_month = ms.sales_month
),
monthly_comparison AS (
    SELECT
        sales_month,
        monthly_revenue,
        LAG(monthly_revenue) OVER (ORDER BY sales_month) AS previous_month_revenue
    FROM complete_months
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
    ) AS growth_percentage
FROM monthly_comparison
ORDER BY sales_month;
```

### 10. Rank products within each category

Calculate completed-order product revenue, rank products inside categories, then return the top three revenue ranks while preserving ties.

**Expected columns:** `category_name`, `product_id`, `product_name`, `product_revenue`, `category_rank`  
**Practice focus:** filtering ranked CTE results

**Answer**

```sql
WITH product_sales AS (
    SELECT
        p.category_id,
        p.product_id,
        p.product_name,
        ROUND(
            SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)),
            2
        ) AS product_revenue
    FROM products AS p
    JOIN order_items AS oi
      ON oi.product_id = p.product_id
    JOIN online_orders AS o
      ON o.order_id = oi.order_id
    WHERE o.status = 'Completed'
    GROUP BY p.category_id, p.product_id, p.product_name
),
ranked_products AS (
    SELECT
        ps.*,
        DENSE_RANK() OVER (
            PARTITION BY category_id
            ORDER BY product_revenue DESC
        ) AS category_rank
    FROM product_sales AS ps
)
SELECT
    c.category_name,
    rp.product_id,
    rp.product_name,
    rp.product_revenue,
    rp.category_rank
FROM ranked_products AS rp
JOIN categories AS c
  ON c.category_id = rp.category_id
WHERE rp.category_rank <= 3
ORDER BY c.category_name, rp.category_rank, rp.product_id;
```

### 11. Display the employee organization tree

Start with employees whose `manager_id` is `NULL` and recursively walk downward. Include depth and an employee-name path such as `Maya Chen > Luis Ramirez`.

**Expected columns:** `employee_id`, `employee_name`, `manager_id`, `organization_level`, `reporting_path`  
**Practice focus:** recursive CTE hierarchy

**Answer**

```sql
WITH RECURSIVE organization AS (
    SELECT
        employee_id,
        full_name AS employee_name,
        manager_id,
        0 AS organization_level,
        full_name::text AS reporting_path
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    SELECT
        e.employee_id,
        e.full_name AS employee_name,
        e.manager_id,
        o.organization_level + 1,
        o.reporting_path || ' > ' || e.full_name
    FROM employees AS e
    JOIN organization AS o
      ON e.manager_id = o.employee_id
)
SELECT
    employee_id,
    employee_name,
    manager_id,
    organization_level,
    reporting_path
FROM organization
ORDER BY reporting_path;
```

### 12. Show an employee's management chain

Starting with employee ID 3, recursively travel upward to the top manager. Number the starting employee as level 0.

**Expected columns:** `employee_id`, `employee_name`, `manager_id`, `levels_above_employee`  
**Practice focus:** upward recursion

**Answer**

```sql
WITH RECURSIVE management_chain AS (
    SELECT
        employee_id,
        full_name AS employee_name,
        manager_id,
        0 AS levels_above_employee
    FROM employees
    WHERE employee_id = 3

    UNION ALL

    SELECT
        manager.employee_id,
        manager.full_name AS employee_name,
        manager.manager_id,
        chain.levels_above_employee + 1
    FROM employees AS manager
    JOIN management_chain AS chain
      ON manager.employee_id = chain.manager_id
)
SELECT employee_id, employee_name, manager_id, levels_above_employee
FROM management_chain
ORDER BY levels_above_employee;
```

### 13. Summarize revenue by management branch

Map every employee to their top-level manager, then calculate employees, completed orders, and revenue for each top-level branch.

**Expected columns:** `top_manager_id`, `top_manager_name`, `branch_employee_count`, `completed_order_count`, `branch_revenue`  
**Practice focus:** recursive hierarchy plus aggregation

**Answer**

```sql
WITH RECURSIVE employee_branches AS (
    SELECT
        employee_id,
        employee_id AS top_manager_id
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    SELECT
        e.employee_id,
        b.top_manager_id
    FROM employees AS e
    JOIN employee_branches AS b
      ON e.manager_id = b.employee_id
)
SELECT
    b.top_manager_id,
    manager.full_name AS top_manager_name,
    COUNT(DISTINCT b.employee_id) AS branch_employee_count,
    COUNT(o.order_id) AS completed_order_count,
    COALESCE(SUM(o.total_amount), 0) AS branch_revenue
FROM employee_branches AS b
JOIN employees AS manager
  ON manager.employee_id = b.top_manager_id
LEFT JOIN online_orders AS o
  ON o.employee_id = b.employee_id
 AND o.status = 'Completed'
GROUP BY b.top_manager_id, manager.full_name
ORDER BY branch_revenue DESC, b.top_manager_id;
```

### 14. Find consecutive purchase streaks

Build a CTE pipeline with one row per customer and purchase month, detect consecutive months, group them into streaks, and return streaks lasting at least three months.

**Expected columns:** `customer_id`, `streak_start_month`, `streak_end_month`, `months_in_streak`  
**Practice focus:** layered CTEs and gaps-and-islands

**Answer**

```sql
WITH customer_months AS (
    SELECT DISTINCT
        customer_id,
        date_trunc('month', order_date)::date AS purchase_month
    FROM online_orders
    WHERE status = 'Completed'
),
month_flags AS (
    SELECT
        customer_id,
        purchase_month,
        CASE
            WHEN purchase_month = (
                LAG(purchase_month) OVER (
                    PARTITION BY customer_id
                    ORDER BY purchase_month
                ) + INTERVAL '1 month'
            )::date
            THEN 0
            ELSE 1
        END AS new_streak
    FROM customer_months
),
streak_groups AS (
    SELECT
        customer_id,
        purchase_month,
        SUM(new_streak) OVER (
            PARTITION BY customer_id
            ORDER BY purchase_month
            ROWS UNBOUNDED PRECEDING
        ) AS streak_id
    FROM month_flags
),
streaks AS (
    SELECT
        customer_id,
        MIN(purchase_month) AS streak_start_month,
        MAX(purchase_month) AS streak_end_month,
        COUNT(*) AS months_in_streak
    FROM streak_groups
    GROUP BY customer_id, streak_id
)
SELECT customer_id, streak_start_month, streak_end_month, months_in_streak
FROM streaks
WHERE months_in_streak >= 3
ORDER BY customer_id, streak_start_month;
```

### 15. Find the customers producing the first 80% of revenue

Calculate lifetime spend, rank customers, and compute cumulative revenue. Return the smallest leading group needed to reach or cross 80%.

**Expected columns:** `customer_id`, `full_name`, `lifetime_spend`, `spend_rank`, `cumulative_revenue`, `cumulative_revenue_percentage`  
**Practice focus:** multi-stage Pareto analysis

**Answer**

```sql
WITH customer_spend AS (
    SELECT
        c.customer_id,
        c.full_name,
        SUM(o.total_amount) AS lifetime_spend
    FROM customers AS c
    JOIN online_orders AS o
      ON o.customer_id = c.customer_id
    WHERE o.status = 'Completed'
    GROUP BY c.customer_id, c.full_name
),
ranked_customers AS (
    SELECT
        cs.*,
        RANK() OVER (ORDER BY lifetime_spend DESC) AS spend_rank,
        SUM(lifetime_spend) OVER () AS total_revenue
    FROM customer_spend AS cs
),
cumulative_spend AS (
    SELECT
        rc.*,
        SUM(lifetime_spend) OVER (
            ORDER BY lifetime_spend DESC, customer_id
            ROWS UNBOUNDED PRECEDING
        ) AS cumulative_revenue
    FROM ranked_customers AS rc
)
SELECT
    customer_id,
    full_name,
    lifetime_spend,
    spend_rank,
    cumulative_revenue,
    ROUND(100 * cumulative_revenue / NULLIF(total_revenue, 0), 2)
        AS cumulative_revenue_percentage
FROM cumulative_spend
WHERE cumulative_revenue - lifetime_spend < total_revenue * 0.80
ORDER BY lifetime_spend DESC, customer_id;
```


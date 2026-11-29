# Common Table Expressions (CTEs) — 15 Scenarios

Use PostgreSQL CTEs to make multi-stage queries readable and to solve recursive hierarchy problems.

### 01. Create a clean completed-orders dataset

Use a CTE to isolate completed orders from 2026, then return them newest first.

**Expected columns:** `order_id`, `customer_id`, `employee_id`, `order_date`, `total_amount`  
**Practice focus:** basic CTE syntax

### 02. Find customers above average lifetime spend

Calculate completed lifetime spend per purchasing customer in one CTE. Return customers above the average of those totals.

**Expected columns:** `customer_id`, `full_name`, `lifetime_spend`  
**Practice focus:** reusing an aggregate CTE

### 03. Build product revenue in stages

First calculate discounted line values from completed orders, then summarize by product, then add product and category details.

**Expected columns:** `product_id`, `product_name`, `category_name`, `units_sold`, `product_revenue`  
**Practice focus:** multiple CTEs and staged aggregation

### 04. Identify orders above each customer's average

Prepare completed orders in one CTE and customer averages in another. Return only orders above the matching customer average.

**Expected columns:** `customer_id`, `order_id`, `order_date`, `total_amount`, `customer_avg_order_value`, `amount_above_average`  
**Practice focus:** joining CTEs

### 05. Find repeat customers by month

Reduce completed orders to one row per customer and calendar month, then return customers active in at least three distinct months.

**Expected columns:** `customer_id`, `full_name`, `first_purchase_month`, `latest_purchase_month`, `active_purchase_months`  
**Practice focus:** deduplication and multi-stage aggregation

### 06. Create a category performance pipeline

Calculate net line revenue from completed orders, summarize by product, then by category. Return units, products sold, category revenue, and average revenue per sold product.

**Expected columns:** `category_id`, `category_name`, `units_sold`, `products_sold`, `category_revenue`, `avg_revenue_per_product`  
**Practice focus:** chained CTEs at different grains

### 07. Compare monthly revenue with targets

Create a `VALUES` CTE with targets of $500 for October 2026 and $700 for November 2026. Calculate actual completed-order revenue and label each month `Met` or `Missed`.

**Expected columns:** `sales_month`, `revenue_target`, `actual_revenue`, `revenue_difference`, `target_status`  
**Practice focus:** `VALUES` inside a CTE

### 08. Produce a complete 30-day sales calendar

Use a parameter CTE with report end date `2026-11-30` and a `generate_series` date spine. Show all 30 dates, using zeros when no completed orders occurred.

**Expected columns:** `sales_date`, `order_count`, `daily_revenue`  
**Practice focus:** date spine and `LEFT JOIN`

### 09. Calculate month-over-month growth

Summarize completed revenue by month in one CTE, then use `LAG()` in another to calculate change and percentage growth safely.

**Expected columns:** `sales_month`, `monthly_revenue`, `previous_month_revenue`, `revenue_change`, `growth_percentage`  
**Practice focus:** CTE plus window function

### 10. Rank products within each category

Calculate completed-order product revenue, rank products inside categories, then return the top three revenue ranks while preserving ties.

**Expected columns:** `category_name`, `product_id`, `product_name`, `product_revenue`, `category_rank`  
**Practice focus:** filtering ranked CTE results

### 11. Display the employee organization tree

Start with employees whose `manager_id` is `NULL` and recursively walk downward. Include depth and an employee-name path such as `Maya Chen > Luis Ramirez`.

**Expected columns:** `employee_id`, `employee_name`, `manager_id`, `organization_level`, `reporting_path`  
**Practice focus:** recursive CTE hierarchy

### 12. Show an employee's management chain

Starting with employee ID 3, recursively travel upward to the top manager. Number the starting employee as level 0.

**Expected columns:** `employee_id`, `employee_name`, `manager_id`, `levels_above_employee`  
**Practice focus:** upward recursion

### 13. Summarize revenue by management branch

Map every employee to their top-level manager, then calculate employees, completed orders, and revenue for each top-level branch.

**Expected columns:** `top_manager_id`, `top_manager_name`, `branch_employee_count`, `completed_order_count`, `branch_revenue`  
**Practice focus:** recursive hierarchy plus aggregation

### 14. Find consecutive purchase streaks

Build a CTE pipeline with one row per customer and purchase month, detect consecutive months, group them into streaks, and return streaks lasting at least three months.

**Expected columns:** `customer_id`, `streak_start_month`, `streak_end_month`, `months_in_streak`  
**Practice focus:** layered CTEs and gaps-and-islands

### 15. Find the customers producing the first 80% of revenue

Calculate lifetime spend, rank customers, and compute cumulative revenue. Return the smallest leading group needed to reach or cross 80%.

**Expected columns:** `customer_id`, `full_name`, `lifetime_spend`, `spend_rank`, `cumulative_revenue`, `cumulative_revenue_percentage`  
**Practice focus:** multi-stage Pareto analysis


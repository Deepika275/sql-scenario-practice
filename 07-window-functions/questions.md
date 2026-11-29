# Window Functions — 15 Scenarios

Unless a question says otherwise, count only completed online orders. Use deterministic ordering whenever rows can tie.

### 01. Number each customer's orders

Assign a sequence number to each customer's online orders, starting at 1 and ordering by `order_date`, then `order_id`.

**Expected columns:** `customer_id`, `order_id`, `order_date`, `order_number`  
**Practice focus:** `ROW_NUMBER()`

### 02. Show a running sales total

Summarize completed revenue by day, then show cumulative revenue through each date.

**Expected columns:** `sales_date`, `daily_revenue`, `running_revenue`  
**Practice focus:** `SUM() OVER`

### 03. Compare each order with the customer average

Show every completed order beside that customer's average completed-order value and the difference between them.

**Expected columns:** `customer_id`, `order_id`, `order_date`, `total_amount`, `customer_avg_order_value`, `difference_from_average`  
**Practice focus:** `AVG() OVER`

### 04. Find time since the previous order

For each completed order, show the customer's previous order date and days since it. The first order should have no prior date.

**Expected columns:** `customer_id`, `order_id`, `order_date`, `previous_order_date`, `days_since_previous_order`  
**Practice focus:** `LAG()`

### 05. Measure month-over-month revenue change

Summarize completed revenue by month, then calculate the amount and percentage change from the previous month. Handle the first month and zero safely.

**Expected columns:** `sales_month`, `monthly_revenue`, `previous_month_revenue`, `revenue_change`, `percentage_change`  
**Practice focus:** aggregate-then-window pattern

### 06. Find the top three products in each category

Calculate completed-order revenue per product and return the top three revenue ranks in each category. Ties share a rank.

**Expected columns:** `category_name`, `product_id`, `product_name`, `product_revenue`, `revenue_rank`  
**Practice focus:** `DENSE_RANK()`

### 07. Rank customers by lifetime spend

Create a customer leaderboard from completed online revenue. Equal spend shares a rank, with gaps after ties.

**Expected columns:** `customer_id`, `full_name`, `lifetime_spend`, `spend_rank`  
**Practice focus:** `RANK()`

### 08. Calculate each order's share of monthly revenue

Show each completed order's value, its month's total revenue, and its percentage contribution to that month.

**Expected columns:** `order_id`, `order_date`, `sales_month`, `total_amount`, `monthly_revenue`, `monthly_revenue_percentage`  
**Practice focus:** partitioned `SUM()`

### 09. Create a seven-day moving sales average

Generate a complete calendar from the first through last sales date, fill no-sale dates with zero revenue, then average the current calendar date and previous six dates.

**Expected columns:** `sales_date`, `daily_revenue`, `seven_day_moving_average`  
**Practice focus:** `ROWS BETWEEN 6 PRECEDING AND CURRENT ROW`

### 10. Show first and latest purchase values

Display every completed order beside the value of that customer's first and latest completed orders. Make the full-partition frame explicit.

**Expected columns:** `customer_id`, `order_id`, `order_date`, `total_amount`, `first_order_value`, `latest_order_value`  
**Practice focus:** `FIRST_VALUE()` and `LAST_VALUE()`

### 11. Segment customers into spending quartiles

Calculate completed lifetime spend and assign purchasing customers to four similarly sized groups, with quartile 1 containing the highest spenders.

**Expected columns:** `customer_id`, `full_name`, `lifetime_spend`, `spending_quartile`  
**Practice focus:** `NTILE(4)`

### 12. Build a monthly employee leaderboard

Calculate completed revenue handled by each employee each month, then rank employees separately within every month.

**Expected columns:** `sales_month`, `employee_id`, `employee_name`, `employee_revenue`, `monthly_rank`  
**Practice focus:** ranking within monthly partitions

### 13. Identify orders in the top 10 percent

Use `CUME_DIST()` ordered by value descending and return completed orders whose cumulative distribution is at most 0.10. Keep all ties at the boundary.

**Expected columns:** `order_id`, `customer_id`, `order_date`, `total_amount`, `distribution_position`  
**Practice focus:** `CUME_DIST()` and distribution boundaries

### 14. Find consecutive monthly purchase streaks

Reduce orders to one row per customer and month, group consecutive months into streaks, and return streaks lasting at least three months.

**Expected columns:** `customer_id`, `streak_start_month`, `streak_end_month`, `months_in_streak`  
**Practice focus:** `ROW_NUMBER()` and gaps-and-islands

### 15. Find the smallest group producing 80% of revenue

Rank customers by spend, calculate cumulative revenue and percentage, and identify the smallest leading group needed to reach at least 80%.

**Expected columns:** `customer_id`, `full_name`, `lifetime_spend`, `spend_rank`, `cumulative_revenue`, `cumulative_revenue_percentage`  
**Practice focus:** running totals and whole-result totals


# Aggregation and Grouping — 15 Scenarios

These exercises move from one-row summaries to grouped reports, `HAVING`, conditional aggregation, and multi-level business metrics.

### 01. Count registered customers

Customer Service wants the total number of customer accounts in the system.

**Expected columns:** `customer_count`

### 02. Summarize product prices

Create a one-row pricing summary for active products showing the lowest, highest, and average unit price. Round the average to two decimal places.

**Expected columns:** `lowest_price`, `highest_price`, `average_price`

### 03. Count online orders by status

Operations needs the number of online orders in each status. Show the most common status first.

**Expected columns:** `status`, `order_count`

### 04. Count active customers by state

Count active customers in each state and sort from the largest customer group to the smallest.

**Expected columns:** `state`, `active_customer_count`

### 05. Summarize products by category

For each `category_id`, return the number of active products and their average unit price. Round the average to two decimals.

**Expected columns:** `category_id`, `active_product_count`, `average_unit_price`

### 06. Calculate completed sales by store

For each store, calculate its number of completed transactions, total revenue, and average transaction value. Include only rows whose status is `Completed`.

**Expected columns:** `store_id`, `transaction_count`, `total_revenue`, `average_transaction_value`

### 07. Find categories with limited stock

Calculate total units in stock for each category and return only categories whose combined stock is below 100 units.

**Expected columns:** `category_id`, `total_units_in_stock`

### 08. Summarize monthly online sales

For each calendar month, calculate the number of completed online orders, total revenue, and average order value. Show the earliest month first.

**Expected columns:** `order_month`, `order_count`, `total_revenue`, `average_order_value`

### 09. Identify repeat online customers

Find customers who placed at least three online orders, regardless of status. Include their first order date, latest order date, and order count.

**Expected columns:** `customer_id`, `first_order_date`, `latest_order_date`, `order_count`

### 10. Find high-spending online customers

Calculate completed online spending per customer. Return only customers with at least $500 in completed orders, highest spend first.

**Expected columns:** `customer_id`, `completed_order_count`, `total_spend`

### 11. Measure discount impact by order

Using `order_items`, calculate every order's value before discounts, total discount amount, and final value. Round monetary results to two decimals.

**Expected columns:** `order_id`, `gross_amount`, `discount_amount`, `net_amount`

### 12. Create a customer-status dashboard

For each state, use conditional aggregation to count active customers, inactive customers, and all customers.

**Expected columns:** `state`, `active_customers`, `inactive_customers`, `total_customers`

### 13. Analyze return reasons

For each return reason, calculate return count, total refunded, and average refund. Include only reasons used at least twice.

**Expected columns:** `reason`, `return_count`, `total_refunded`, `average_refund`

### 14. Compare online order outcomes by month

Build a monthly report that counts completed, cancelled, refunded, and open orders. Treat `Paid` and `Pending` as open.

**Expected columns:** `order_month`, `completed_orders`, `cancelled_orders`, `refunded_orders`, `open_orders`, `total_orders`

### 15. Find large multi-product orders

Group `order_items` by order. Return orders containing at least two distinct products and more than three total units, including their net value after discounts.

**Expected columns:** `order_id`, `distinct_product_count`, `total_units`, `net_order_value`


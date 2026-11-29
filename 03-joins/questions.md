# SQL JOINs — 15 Scenarios

The questions progress from two-table joins to self joins, anti-joins, pre-aggregated joins, and data-quality checks.

### 01. Customer order directory

Customer Service needs every online order with the customer who placed it. Include only orders connected to a valid customer and sort newest first.

**Expected columns:** `order_id`, `order_date`, `customer_name`, `status`  
**JOIN focus:** `INNER JOIN`

### 02. Product catalog with categories

Merchandising wants a readable list of active products with valid category records.

**Expected columns:** `product_id`, `product_name`, `category_name`, `unit_price`  
**JOIN focus:** `INNER JOIN`

### 03. Detailed completed-order lines

Finance needs completed orders at line-item level. Show the customer, product, quantity, price, and line total after discount.

**Expected columns:** `order_id`, `order_date`, `customer_name`, `product_name`, `quantity`, `unit_price`, `line_total`  
**JOIN focus:** multiple `INNER JOIN`s

### 04. Customers with or without orders

Marketing wants one row per customer, including customers who never ordered. Their `order_count` must be zero.

**Expected columns:** `customer_id`, `customer_name`, `email`, `order_count`  
**JOIN focus:** `LEFT JOIN`

### 05. Products that have never sold

Inventory needs active products that have never appeared in `order_items`. Include the category when available.

**Expected columns:** `product_id`, `product_name`, `category_name`, `unit_price`  
**JOIN focus:** `LEFT JOIN` anti-join

### 06. Order payment check

Accounting wants every online order compared with successful payments. Calculate the line-item order total, successful amount paid, and remaining balance. Avoid multiplying totals when an order has several items and payments.

**Expected columns:** `order_id`, `order_total`, `amount_paid`, `remaining_balance`  
**JOIN focus:** pre-aggregated `LEFT JOIN`s

### 07. Shipping-address audit

Operations must verify that each shipping address belongs to the customer placing the order. Label each order `Valid`, `Missing`, or `Mismatch`.

**Expected columns:** `order_id`, `customer_name`, `shipping_city`, `shipping_state`, `address_check`  
**JOIN focus:** `INNER JOIN` plus `LEFT JOIN`

### 08. Employee and department directory

Human Resources wants all employees, including people without a department. Display `Unassigned` when no department exists.

**Expected columns:** `employee_id`, `employee_name`, `department_name`  
**JOIN focus:** `LEFT JOIN`

### 09. Employee-manager reporting lines

Management needs every employee with their manager and department. Display `No Manager` for top-level employees.

**Expected columns:** `employee_id`, `employee_name`, `manager_name`, `department_name`  
**JOIN focus:** self `LEFT JOIN`

### 10. Customer referral relationships

Growth wants customers who were referred by another customer. Show both names and signup dates, plus the days between signups.

**Expected columns:** `referred_customer`, `referrer`, `referred_signup_date`, `referrer_signup_date`, `days_between_signups`  
**JOIN focus:** self `INNER JOIN`

### 11. Supplier product coverage

Procurement wants every supplier, including suppliers with no active products. Count active products and calculate their average price.

**Expected columns:** `supplier_id`, `supplier_name`, `country`, `active_product_count`, `average_unit_price`  
**JOIN focus:** `LEFT JOIN` with conditional aggregation

### 12. Category sales scorecard

Leadership needs every category, including categories with no sales. Count distinct completed orders, units sold, and net line-item revenue.

**Expected columns:** `category_id`, `category_name`, `completed_order_count`, `units_sold`, `revenue`  
**JOIN focus:** chained `LEFT JOIN`s with careful filters

### 13. Warehouse stock-coverage matrix

Create every active-product and warehouse combination, even when no inventory row exists. Missing inventory is `Out of Stock`. For existing rows, use `Low Stock` when quantity is less than or equal to its reorder level and `Healthy` otherwise.

**Expected columns:** `product_id`, `product_name`, `warehouse_id`, `warehouse_name`, `quantity_on_hand`, `stock_status`  
**JOIN focus:** `CROSS JOIN` followed by `LEFT JOIN`

### 14. Return impact by order line

Returns needs every order item, including items never returned. Sum repeated returns and show quantities purchased, returned, and kept, plus `Not Returned`, `Partially Returned`, or `Fully Returned`.

**Expected columns:** `order_id`, `customer_name`, `product_name`, `quantity_purchased`, `quantity_returned`, `quantity_kept`, `return_status`  
**JOIN focus:** multiple joins plus a pre-aggregated `LEFT JOIN`

### 15. Missing order-payment relationships

Data Quality needs orders with no payment record and imported payments whose `order_id` matches no order. Label each issue and return only mismatches.

**Expected columns:** `order_id`, `payment_id`, `payment_date`, `amount`, `issue_type`  
**JOIN focus:** `FULL OUTER JOIN`


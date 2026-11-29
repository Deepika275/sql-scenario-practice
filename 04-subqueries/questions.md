# Subqueries — 15 Scenarios

Practice scalar, list, correlated, derived-table, `EXISTS`, `ANY`, `ALL`, and relational-division subqueries.

### 01. Products above the catalog average

Review active products priced above the average active-product price. Show the catalog average beside each result.

**Expected columns:** `product_id`, `product_name`, `unit_price`, `catalog_average_price`  
**Practice focus:** scalar subquery

### 02. Customers who completed an order

Return each customer with at least one completed online order. Do not join `customers` to `online_orders` in the outer query.

**Expected columns:** `customer_id`, `full_name`, `email`  
**Practice focus:** `IN`

### 03. Products never ordered

Return active products absent from `order_items`, without a join in the outer query.

**Expected columns:** `product_id`, `product_name`, `unit_price`  
**Practice focus:** correlated `NOT EXISTS`

### 04. Orders on the latest order date

Find the latest date in `online_orders` and return every order placed that day.

**Expected columns:** `order_id`, `customer_id`, `order_date`, `status`  
**Practice focus:** scalar aggregate subquery

### 05. Suppliers with active products

Return suppliers that provide at least one active product, with no duplicate supplier rows.

**Expected columns:** `supplier_id`, `supplier_name`, `country`  
**Practice focus:** correlated `EXISTS`

### 06. Products above their category average

Compare every active product with the average active-product price in its own category. Exclude uncategorized products.

**Expected columns:** `product_id`, `product_name`, `category_id`, `unit_price`, `category_average_price`  
**Practice focus:** correlated scalar subquery

### 07. Orders worth more than the average order

Calculate each order total from its discounted line items, calculate the average of those totals, and return orders above it.

**Expected columns:** `order_id`, `order_date`, `order_total`, `average_order_total`  
**Practice focus:** derived tables and nested aggregation

### 08. Customers whose spending is above average

Calculate completed lifetime spend per purchasing customer, then return customers above the average of those customer totals.

**Expected columns:** `customer_id`, `full_name`, `lifetime_spend`, `average_customer_spend`  
**Practice focus:** aggregation over a derived table

### 09. Most expensive product in each category

Return the highest-priced active product in every category. Preserve ties.

**Expected columns:** `category_id`, `product_id`, `product_name`, `unit_price`  
**Practice focus:** correlated `MAX` subquery

### 10. Orders above each customer's normal spend

Return completed orders larger than that customer's average completed order value. Exclude the current order from its comparison average.

**Expected columns:** `order_id`, `customer_id`, `total_amount`, `customer_other_order_average`  
**Practice focus:** correlated comparison

### 11. Products more expensive than any drinkware item

Return active products outside `Coffee and Drinkware` whose price is higher than at least one active product in that category.

**Expected columns:** `product_id`, `product_name`, `category_id`, `unit_price`  
**Practice focus:** `> ANY`

### 12. Products more expensive than all drinkware items

Return active products outside `Coffee and Drinkware` priced above every active product in that category. Add a SQL comment about empty-set behavior.

**Expected columns:** `product_id`, `product_name`, `category_id`, `unit_price`  
**Practice focus:** `> ALL`

### 13. Employees above their department average

Count completed orders handled by every employee, including zero. Exclude unassigned employees, then return people whose count is above their department's average employee count.

**Expected columns:** `employee_id`, `employee_name`, `department_id`, `completed_order_count`, `department_average_count`  
**Practice focus:** nested derived tables and correlated comparison

### 14. Products purchased by every completed-order customer in Austin

Find products purchased by every Austin customer who has at least one completed online order. Do not hard-code the qualifying customer count.

**Expected columns:** `product_id`, `product_name`  
**Practice focus:** double `NOT EXISTS`

### 15. Customers who bought every affordable drinkware product

Return customers who bought every active `Coffee and Drinkware` product priced below $25 in completed online orders. Add a comment explaining empty-set behavior.

**Expected columns:** `customer_id`, `full_name`  
**Practice focus:** relational division with nested `NOT EXISTS`


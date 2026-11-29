# Data Retrieval and Filtering — 15 Scenarios

These questions use one table at a time so you can focus on `SELECT`, filtering, sorting, expressions, and result shaping.

### 01. Browse the active catalog

The merchandising team needs a simple list of products currently available for sale. Return only active products, with the least expensive products first.

**Expected columns:** `product_id`, `product_name`, `unit_price`

### 02. Find products that need restocking

The warehouse replenishes any active product with fewer than 15 units remaining. List those products from lowest to highest stock level.

**Expected columns:** `product_id`, `product_name`, `stock_quantity`

### 03. Build a regional customer list

A regional promotion will be sent to active customers in Texas, Oklahoma, or Louisiana. Sort by state and then customer name.

**Expected columns:** `customer_id`, `full_name`, `email`, `state`

### 04. Locate customers using Gmail

Marketing wants to review customer accounts whose email address ends in `@gmail.com`. Make the match case-insensitive.

**Expected columns:** `customer_id`, `full_name`, `email`

### 05. Review orders in the reporting window

Customer Support needs online orders placed from `2026-11-01` through `2026-11-30`, inclusive. Show the newest orders first.

**Expected columns:** `order_id`, `customer_id`, `order_date`, `status`, `total_amount`

### 06. Identify orders waiting to ship

Find online orders whose status is `Paid` but whose `shipped_date` is missing. Put the oldest order first.

**Expected columns:** `order_id`, `customer_id`, `order_date`, `total_amount`

### 07. List customer locations

Create an alphabetical list of unique city and state combinations represented in `customers`.

**Expected columns:** `city`, `state`

### 08. Calculate line-item totals

For every order item, calculate its value before discount and its final value after applying `discount_pct`. Round the final value to two decimal places.

**Expected columns:** `order_item_id`, `order_id`, `gross_amount`, `net_amount`

### 09. Label inventory levels

Assign each product an inventory label: `Out of stock` for 0 units, `Low stock` for 1–14 units, and `In stock` for 15 or more. Sort from lowest to highest quantity.

**Expected columns:** `product_id`, `product_name`, `stock_quantity`, `inventory_status`

### 10. Create display-friendly customer names

Return each active customer with their name in uppercase and a location label formatted as `City, ST`. Sort by the original full name.

**Expected columns:** `customer_id`, `display_name`, `location`

### 11. Review recently launched products

Find products launched during calendar year 2025. Include active and inactive products and show the newest launch first.

**Expected columns:** `product_id`, `product_name`, `launched_at`, `is_active`

### 12. Exclude closed order outcomes

Return online orders that are not `Completed`, `Cancelled`, or `Refunded`. Use a filter that makes the excluded statuses easy to read.

**Expected columns:** `order_id`, `customer_id`, `order_date`, `status`

### 13. Create a customer-support sample

Return the five earliest customer accounts. If two customers share a signup date, use `customer_id` as the tie-breaker.

**Expected columns:** `customer_id`, `full_name`, `signup_date`

### 14. Find high-value orders

Finance reviews online orders worth between $100 and $500, inclusive. Return the highest-value order first.

**Expected columns:** `order_id`, `customer_id`, `order_date`, `total_amount`

### 15. Rank products by inventory value

Calculate `unit_price * stock_quantity` for each active product and return the five products with the highest current inventory value.

**Expected columns:** `product_id`, `product_name`, `inventory_value`


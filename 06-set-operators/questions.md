# Set Operators — 15 Scenarios

Practice `UNION`, `UNION ALL`, `INTERSECT`, and `EXCEPT`. Pay attention to column order, compatible data types, duplicates, and final sorting.

### 01. Create one sales feed

Combine online and store orders into a single transaction feed. Preserve every row and identify the sales channel.

**Expected columns:** `transaction_id`, `customer_id`, `transaction_date`, `status`, `total_amount`, `sales_channel`  
**Practice focus:** `UNION ALL`

### 02. Build a combined contact list

Create one distinct email list from `customers` and `prospects`, even when an address exists in both.

**Expected columns:** `email`  
**Practice focus:** `UNION`

### 03. Combine current and archived online orders

Build a complete online history from `online_orders` and online rows in `archived_orders`. Preserve all source records.

**Expected columns:** `order_id`, `customer_id`, `order_date`, `status`, `total_amount`  
**Practice focus:** `UNION ALL`

### 04. Reconstruct the full product catalog

Combine current and discontinued products. Align current and last prices and add `Active`, `Inactive`, or `Discontinued` as `catalog_status`.

**Expected columns:** `product_id`, `product_name`, `unit_price`, `catalog_status`  
**Practice focus:** aligned expressions with `UNION ALL`

### 05. Find every date with sales activity

Return a unique chronological list of dates with at least one online or store transaction.

**Expected columns:** `sales_date`  
**Practice focus:** duplicate removal with `UNION`

### 06. Find customers who bought only online

Return customers who appear in completed online orders but not completed store orders.

**Expected columns:** `customer_id`  
**Practice focus:** `EXCEPT`

### 07. Build a cancellation report

Combine cancelled online and store transactions, preserve every row, and identify the source channel.

**Expected columns:** `transaction_id`, `customer_id`, `transaction_date`, `total_amount`, `sales_channel`  
**Practice focus:** filtered `UNION ALL`

### 08. Create an open-order work queue

Combine `Paid` online orders with `Reserved` store orders. Give both a common label of `Needs attention` and keep the source channel.

**Expected columns:** `transaction_id`, `customer_id`, `transaction_date`, `queue_status`, `sales_channel`

### 09. Compare channel totals

Create one summary row for completed online sales and one for completed store sales. Aggregate each branch before combining them.

**Expected columns:** `sales_channel`, `transaction_count`, `total_revenue`

### 10. Create an inventory exception list

Combine active products with fewer than 15 units and every discontinued product. Use `Low stock` or `Discontinued`; return `NULL` stock for discontinued items.

**Expected columns:** `product_id`, `product_name`, `stock_quantity`, `exception_reason`

### 11. Review high-value transactions

Combine online and store transactions worth at least $100, preserve all rows, identify the channel, and sort the final result by amount descending.

**Expected columns:** `transaction_id`, `customer_id`, `transaction_date`, `total_amount`, `sales_channel`

### 12. Build a customer activity timeline

Combine completed online purchases with returns. Purchases are positive and refunds are negative. Show newest activity first.

**Expected columns:** `activity_id`, `customer_id`, `activity_date`, `activity_type`, `amount`

### 13. Prepare a year-end order export

Combine current and archived online orders from calendar year 2026, preserving every source row for audit purposes.

**Expected columns:** `order_id`, `customer_id`, `order_date`, `status`, `total_amount`

### 14. Explain `UNION` versus `UNION ALL`

Build a customer/prospect email list twice: once with `UNION` and once with `UNION ALL`. Compare the row counts and explain the difference in a SQL comment.

**Expected columns for each query:** `email`

### 15. Identify cross-channel customers

Return customer IDs that have at least one completed online order and at least one completed store order.

**Expected columns:** `customer_id`  
**Practice focus:** `INTERSECT`


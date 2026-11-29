-- SQL Scenario Practice sample data
-- Run schema.sql before this file.

BEGIN;

TRUNCATE TABLE
    returns,
    payments,
    order_items,
    archived_orders,
    store_orders,
    online_orders,
    inventory,
    warehouses,
    addresses,
    discontinued_products,
    products,
    suppliers,
    categories,
    prospects,
    customers,
    employees,
    departments,
    stores
RESTART IDENTITY CASCADE;

INSERT INTO departments (department_id, department_name) VALUES
    (1, 'Sales'),
    (2, 'Operations'),
    (3, 'Customer Success'),
    (4, 'Finance');

INSERT INTO employees (employee_id, full_name, manager_id, department_id, hire_date) VALUES
    (1, 'Maya Chen', NULL, 1, '2021-02-08'),
    (4, 'Noah Williams', NULL, 2, '2020-07-13'),
    (6, 'Ethan Kim', NULL, 3, '2022-01-17'),
    (8, 'Daniel Scott', NULL, 4, '2019-09-23');

INSERT INTO employees (employee_id, full_name, manager_id, department_id, hire_date) VALUES
    (2, 'Luis Ramirez', 1, 1, '2022-04-04'),
    (3, 'Aisha Patel', 1, 1, '2023-06-12'),
    (5, 'Emma Brooks', 4, 2, '2023-03-20'),
    (7, 'Olivia Martin', NULL, NULL, '2025-01-06');

INSERT INTO stores (store_id, store_name, city, state) VALUES
    (1, 'Downtown Austin', 'Austin', 'TX'),
    (2, 'North Dallas', 'Dallas', 'TX'),
    (3, 'Bricktown', 'Oklahoma City', 'OK');

INSERT INTO customers (
    customer_id, full_name, email, city, state, country, signup_date,
    customer_status, referred_by_customer_id
) VALUES
    (1, 'Ava Turner', 'ava.turner@gmail.com', 'Austin', 'TX', 'United States', '2024-01-10', 'Active', NULL),
    (2, 'Liam Carter', 'liam.carter@example.com', 'Dallas', 'TX', 'United States', '2024-02-15', 'Active', NULL),
    (3, 'Sofia Rivera', 'sofia.rivera@gmail.com', 'Houston', 'TX', 'United States', '2024-03-11', 'Active', NULL),
    (4, 'Mia Garcia', 'mia.garcia@example.com', 'Tulsa', 'OK', 'United States', '2024-04-22', 'Active', NULL),
    (5, 'Ethan Lee', 'ethan.lee@gmail.com', 'New Orleans', 'LA', 'United States', '2024-05-19', 'Active', NULL);

INSERT INTO customers (
    customer_id, full_name, email, city, state, country, signup_date,
    customer_status, referred_by_customer_id
) VALUES
    (6, 'Grace Kim', 'grace.kim@example.com', 'Austin', 'TX', 'United States', '2024-06-07', 'Active', 1),
    (7, 'Owen Taylor', 'owen.taylor@example.com', 'Norman', 'OK', 'United States', '2024-07-14', 'Active', 4),
    (8, 'Chloe Davis', 'chloe.davis@gmail.com', 'Baton Rouge', 'LA', 'United States', '2024-08-02', 'Active', 5),
    (9, 'Leo Wilson', 'leo.wilson@example.com', 'Plano', 'TX', 'United States', '2024-09-18', 'Inactive', 2),
    (10, 'Zoe Anderson', 'zoe.anderson@example.com', 'Shreveport', 'LA', 'United States', '2024-10-09', 'Active', 3),
    (11, 'Isaac Thomas', 'isaac.thomas@gmail.com', 'Edmond', 'OK', 'United States', '2025-01-16', 'Active', 7),
    (12, 'Nora Martinez', 'nora.martinez@example.com', 'Austin', 'TX', 'United States', '2025-02-21', 'Inactive', NULL),
    (13, 'Caleb Brown', 'caleb.brown@example.com', 'Lubbock', 'TX', 'United States', '2025-04-03', 'Active', 2),
    (14, 'Lily Nguyen', 'lily.nguyen@gmail.com', 'Tulsa', 'OK', 'United States', '2025-06-28', 'Active', 4),
    (15, 'Mason Clark', 'mason.clark@example.com', 'Lafayette', 'LA', 'United States', '2025-08-12', 'Active', NULL);

INSERT INTO prospects (prospect_id, full_name, email, city, state, lead_source, created_at) VALUES
    (1, 'Ava Turner', 'ava.turner@gmail.com', 'Austin', 'TX', 'Referral', '2026-08-01'),
    (2, 'Harper Lewis', 'harper.lewis@example.com', 'Dallas', 'TX', 'Webinar', '2026-08-10'),
    (3, 'Elijah Hall', 'elijah.hall@gmail.com', 'Tulsa', 'OK', 'Trade Show', '2026-08-18'),
    (4, 'Amelia Young', 'amelia.young@example.com', 'New Orleans', 'LA', 'Paid Search', '2026-09-03'),
    (5, 'James King', 'james.king@example.com', 'Austin', 'TX', 'Newsletter', '2026-09-11'),
    (6, 'Sofia Rivera', 'sofia.rivera@gmail.com', 'Houston', 'TX', 'Referral', '2026-09-17'),
    (7, 'Charlotte Wright', 'charlotte.wright@example.com', 'Norman', 'OK', 'Webinar', '2026-10-05'),
    (8, 'Benjamin Green', 'benjamin.green@example.com', 'Baton Rouge', 'LA', 'Organic Search', '2026-10-20'),
    (9, 'Harper Lewis', 'HARPER.LEWIS@example.com', 'Dallas', 'TX', 'Newsletter', '2026-11-02');

INSERT INTO categories (category_id, category_name) VALUES
    (1, 'Computer Accessories'),
    (2, 'Office Supplies'),
    (3, 'Home Office'),
    (4, 'Travel'),
    (5, 'Coffee and Drinkware'),
    (6, 'Seasonal');

INSERT INTO suppliers (supplier_id, supplier_name, country) VALUES
    (1, 'Northstar Tech', 'United States'),
    (2, 'Paper Trail Co.', 'Canada'),
    (3, 'Bright Desk Ltd.', 'United Kingdom'),
    (4, 'Trailbound Goods', 'United States'),
    (5, 'Morning Works', 'Mexico'),
    (6, 'Harbor Wholesale', 'United States');

INSERT INTO products (
    product_id, product_name, category_id, supplier_id, unit_price,
    stock_quantity, is_active, launched_at
) VALUES
    (101, 'Aluminum Laptop Stand', 3, 3, 49.99, 32, TRUE, '2024-01-15'),
    (102, 'Mechanical Keyboard', 1, 1, 89.00, 18, TRUE, '2024-02-01'),
    (103, 'Wireless Mouse', 1, 1, 35.00, 45, TRUE, '2024-02-01'),
    (104, '27-inch Monitor', 1, 1, 249.00, 9, TRUE, '2024-03-12'),
    (105, 'Hardcover Notebook', 2, 2, 6.50, 120, TRUE, '2024-01-20'),
    (106, 'Gel Pen Set', 2, 2, 8.00, 75, TRUE, '2024-01-20'),
    (107, 'Adjustable Desk Lamp', 3, 3, 42.00, 14, TRUE, '2024-04-10'),
    (108, 'Ceramic Coffee Mug', 5, 5, 14.00, 40, TRUE, '2024-05-05'),
    (109, 'Commuter Backpack', 4, 4, 65.00, 22, TRUE, '2024-06-18'),
    (110, 'Insulated Water Bottle', 5, 5, 22.00, 30, TRUE, '2024-06-18'),
    (111, 'HD Webcam', 1, 1, 75.00, 12, TRUE, '2024-07-09'),
    (112, 'Seven-Port USB Hub', 1, 1, 29.00, 27, TRUE, '2024-07-09'),
    (113, 'Cable Organizer Kit', 3, 3, 18.00, 0, TRUE, '2025-02-14'),
    (114, 'Stainless Travel Tumbler', 5, 5, 26.00, 8, TRUE, '2025-03-01'),
    (115, 'Legacy Phone Dock', 1, 1, 39.00, 4, FALSE, '2023-08-10');

INSERT INTO discontinued_products (
    product_id, product_name, category_id, last_unit_price, discontinued_date
) VALUES
    (201, 'Compact Wired Mouse', 1, 18.00, '2025-01-31'),
    (202, 'Pocket Notebook', 2, 4.50, '2025-05-15'),
    (203, 'Canvas Daypack', 4, 48.00, '2025-08-01'),
    (204, 'Glass Coffee Cup', 5, 12.00, '2026-02-28');

INSERT INTO addresses (address_id, customer_id, address_type, street, city, state, country) VALUES
    (1, 1, 'Home', '101 Cedar Street', 'Austin', 'TX', 'United States'),
    (2, 1, 'Work', '500 Congress Avenue', 'Austin', 'TX', 'United States'),
    (3, 2, 'Home', '44 Oak Lane', 'Dallas', 'TX', 'United States'),
    (4, 3, 'Home', '72 Bayou Drive', 'Houston', 'TX', 'United States'),
    (5, 4, 'Home', '18 Peoria Avenue', 'Tulsa', 'OK', 'United States'),
    (6, 5, 'Home', '230 Magazine Street', 'New Orleans', 'LA', 'United States'),
    (7, 6, 'Home', '9 Barton Road', 'Austin', 'TX', 'United States'),
    (8, 7, 'Home', '55 Campus Corner', 'Norman', 'OK', 'United States'),
    (9, 8, 'Home', '120 River Road', 'Baton Rouge', 'LA', 'United States'),
    (10, 9, 'Home', '808 Parker Way', 'Plano', 'TX', 'United States'),
    (11, 10, 'Home', '64 Market Street', 'Shreveport', 'LA', 'United States'),
    (12, 11, 'Home', '32 Broadway', 'Edmond', 'OK', 'United States'),
    (13, 12, 'Home', '710 South First', 'Austin', 'TX', 'United States'),
    (14, 13, 'Home', '19 Mesa Road', 'Lubbock', 'TX', 'United States'),
    (15, 14, 'Home', '88 Riverside Drive', 'Tulsa', 'OK', 'United States');

INSERT INTO warehouses (warehouse_id, warehouse_name, city) VALUES
    (1, 'Central Texas', 'Austin'),
    (2, 'Red River', 'Dallas'),
    (3, 'Gulf South', 'Baton Rouge');

INSERT INTO inventory (product_id, warehouse_id, quantity_on_hand, reorder_level) VALUES
    (101, 1, 18, 10), (101, 2, 14, 10),
    (102, 1, 6, 8), (102, 2, 12, 8),
    (103, 1, 25, 10), (103, 3, 20, 10),
    (104, 1, 4, 5), (104, 2, 5, 5),
    (105, 1, 60, 20), (105, 2, 35, 20), (105, 3, 25, 20),
    (106, 2, 40, 15), (106, 3, 35, 15),
    (107, 1, 14, 6),
    (108, 1, 15, 8), (108, 3, 25, 8),
    (109, 2, 12, 6), (109, 3, 10, 6),
    (110, 1, 18, 8), (110, 3, 12, 8),
    (111, 2, 12, 5),
    (112, 1, 27, 8),
    (113, 1, 0, 5),
    (114, 3, 8, 6);

INSERT INTO online_orders (
    order_id, customer_id, employee_id, shipping_address_id,
    order_date, status, total_amount, shipped_date
) VALUES
    (1001, 1, 2, 1, '2026-01-15', 'Completed', 159.00, '2026-01-17'),
    (1002, 1, 3, 1, '2026-02-15', 'Completed', 249.00, '2026-02-17'),
    (1003, 1, 2, 2, '2026-03-15', 'Completed', 105.00, '2026-03-17'),
    (1004, 1, 3, 1, '2026-04-15', 'Completed', 99.98, '2026-04-16'),
    (1005, 1, 2, 1, '2026-05-15', 'Completed', 70.00, '2026-05-18'),
    (1006, 1, 3, 2, '2026-06-15', 'Completed', 109.00, '2026-06-17'),
    (1007, 2, 2, 3, '2026-01-20', 'Completed', 104.00, '2026-01-22'),
    (1008, 2, 3, 3, '2026-03-20', 'Completed', 160.20, '2026-03-22'),
    (1009, 2, 2, 3, '2026-05-20', 'Completed', 105.00, '2026-05-23'),
    (1010, 3, 3, 4, '2026-02-10', 'Completed', 473.10, '2026-02-13'),
    (1011, 3, 2, 4, '2026-04-10', 'Completed', 130.00, '2026-04-12'),
    (1012, 3, 3, 4, '2026-06-10', 'Completed', 84.00, '2026-06-12'),
    (1013, 4, 2, 5, '2026-07-05', 'Completed', 56.00, '2026-07-07'),
    (1014, 4, 3, 5, '2026-08-05', 'Completed', 130.00, '2026-08-08'),
    (1015, 4, 2, 5, '2026-09-05', 'Completed', 66.00, '2026-09-07'),
    (1016, 5, 3, 6, '2026-08-12', 'Completed', 135.00, '2026-08-14'),
    (1017, 5, 2, 6, '2026-10-12', 'Completed', 107.99, '2026-10-14'),
    (1018, 5, 3, 6, '2026-11-12', 'Completed', 124.00, '2026-11-14'),
    (1019, 6, 2, 7, '2026-09-18', 'Completed', 324.00, '2026-09-20'),
    (1020, 6, 3, 7, '2026-10-18', 'Completed', 48.50, '2026-10-20'),
    (1021, 6, 2, 7, '2026-11-18', 'Completed', 56.00, '2026-11-20'),
    (1022, 7, 3, 8, '2026-10-25', 'Completed', 87.00, '2026-10-27'),
    (1023, 7, 2, 8, '2026-11-05', 'Completed', 138.99, '2026-11-07'),
    (1024, 7, 3, 9, '2026-11-20', 'Completed', 99.00, '2026-11-22'),
    (1025, 8, 5, 9, '2026-11-22', 'Pending', 249.00, NULL),
    (1026, 9, 5, 10, '2026-11-23', 'Paid', 75.00, NULL),
    (1027, 10, 5, 11, '2026-11-24', 'Cancelled', 52.00, NULL),
    (1028, 11, 5, 12, '2026-11-25', 'Completed', 89.00, '2026-11-27');

INSERT INTO store_orders (
    sale_id, customer_id, employee_id, store_id, sale_date, status, total_amount
) VALUES
    (5001, 1, 2, 1, '2026-01-18', 'Completed', 85.00),
    (5002, 2, 3, 2, '2026-02-18', 'Completed', 120.00),
    (5003, 3, 2, 1, '2026-03-18', 'Cancelled', 55.00),
    (5004, 4, 3, 3, '2026-04-18', 'Completed', 330.00),
    (5005, 5, 2, 1, '2026-05-18', 'Completed', 65.00),
    (5006, 6, 3, 2, '2026-06-18', 'Reserved', 98.00),
    (5007, 7, 2, 3, '2026-07-18', 'Completed', 1100.00),
    (5008, 8, 3, 1, '2026-08-18', 'Completed', 75.00),
    (5009, 9, 2, 2, '2026-09-18', 'Cancelled', 49.00),
    (5010, 10, 3, 3, '2026-10-18', 'Completed', 1500.00),
    (5011, 11, 2, 1, '2026-11-18', 'Completed', 45.00),
    (5012, 1, 3, 2, '2026-11-26', 'Completed', 210.00);

INSERT INTO archived_orders (
    order_id, customer_id, order_date, status, sales_channel, total_amount
) VALUES
    (9001, 1, '2024-02-14', 'Completed', 'Online', 129.00),
    (9002, 2, '2024-04-03', 'Completed', 'Online', 88.00),
    (9003, 3, '2024-07-19', 'Cancelled', 'Online', 210.00),
    (9004, 4, '2025-01-11', 'Completed', 'Store', 64.00),
    (9005, 5, '2025-05-24', 'Completed', 'Online', 315.00),
    (9006, 6, '2025-09-02', 'Completed', 'Store', 140.00),
    (9007, 7, '2026-01-03', 'Completed', 'Online', 52.00);

INSERT INTO order_items (
    order_item_id, order_id, product_id, quantity, unit_price, discount_pct
) VALUES
    (1, 1001, 102, 1, 89.00, 0), (2, 1001, 103, 2, 35.00, 0),
    (3, 1002, 104, 1, 249.00, 0),
    (4, 1003, 105, 10, 6.50, 0), (5, 1003, 106, 5, 8.00, 0),
    (6, 1004, 101, 2, 49.99, 0),
    (7, 1005, 107, 1, 42.00, 0), (8, 1005, 108, 2, 14.00, 0),
    (9, 1006, 109, 1, 65.00, 0), (10, 1006, 110, 2, 22.00, 0),
    (11, 1007, 111, 1, 75.00, 0), (12, 1007, 112, 1, 29.00, 0),
    (13, 1008, 102, 2, 89.00, 10),
    (14, 1009, 103, 3, 35.00, 0),
    (15, 1010, 104, 2, 249.00, 5),
    (16, 1011, 105, 20, 6.50, 0),
    (17, 1012, 107, 2, 42.00, 0),
    (18, 1013, 108, 4, 14.00, 0),
    (19, 1014, 109, 2, 65.00, 0),
    (20, 1015, 110, 3, 22.00, 0),
    (21, 1016, 111, 2, 75.00, 10),
    (22, 1017, 101, 1, 49.99, 0), (23, 1017, 112, 2, 29.00, 0),
    (24, 1018, 102, 1, 89.00, 0), (25, 1018, 103, 1, 35.00, 0),
    (26, 1019, 104, 1, 249.00, 0), (27, 1019, 111, 1, 75.00, 0),
    (28, 1020, 105, 5, 6.50, 0), (29, 1020, 106, 2, 8.00, 0),
    (30, 1021, 107, 1, 42.00, 0), (31, 1021, 108, 1, 14.00, 0),
    (32, 1022, 109, 1, 65.00, 0), (33, 1022, 110, 1, 22.00, 0),
    (34, 1023, 101, 1, 49.99, 0), (35, 1023, 102, 1, 89.00, 0),
    (36, 1024, 103, 2, 35.00, 0), (37, 1024, 112, 1, 29.00, 0),
    (38, 1025, 104, 1, 249.00, 0),
    (39, 1026, 111, 1, 75.00, 0),
    (40, 1027, 105, 8, 6.50, 0),
    (41, 1028, 102, 1, 89.00, 0);

INSERT INTO payments (
    payment_id, order_id, payment_date, amount, payment_method, status
) VALUES
    (1, 1001, '2026-01-15', 100.00, 'Credit Card', 'Successful'),
    (2, 1001, '2026-01-16', 59.00, 'Gift Card', 'Successful'),
    (3, 1002, '2026-02-15', 249.00, 'Credit Card', 'Successful'),
    (4, 1003, '2026-03-15', 105.00, 'Credit Card', 'Failed'),
    (5, 1004, '2026-04-15', 99.98, 'PayPal', 'Successful'),
    (6, 1005, '2026-05-15', 70.00, 'Debit Card', 'Successful'),
    (7, 1006, '2026-06-15', 109.00, 'Credit Card', 'Successful'),
    (8, 1007, '2026-01-20', 104.00, 'PayPal', 'Successful'),
    (9, 1008, '2026-03-20', 160.20, 'Credit Card', 'Successful'),
    (10, 1010, '2026-02-10', 473.10, 'Credit Card', 'Successful'),
    (11, 1011, '2026-04-10', 130.00, 'Debit Card', 'Successful'),
    (12, 1012, '2026-06-10', 84.00, 'PayPal', 'Successful'),
    (13, 1013, '2026-07-05', 56.00, 'Gift Card', 'Successful'),
    (14, 1014, '2026-08-05', 65.00, 'Credit Card', 'Successful'),
    (15, 1015, '2026-09-05', 66.00, 'Debit Card', 'Successful'),
    (16, 1016, '2026-08-12', 135.00, 'Credit Card', 'Successful'),
    (17, 1017, '2026-10-12', 107.99, 'PayPal', 'Successful'),
    (18, 1018, '2026-11-12', 124.00, 'Credit Card', 'Successful'),
    (19, 1019, '2026-09-18', 324.00, 'Credit Card', 'Successful'),
    (20, 1020, '2026-10-18', 48.50, 'Debit Card', 'Successful'),
    (21, 1021, '2026-11-18', 56.00, 'Gift Card', 'Successful'),
    (22, 1023, '2026-11-05', 138.99, 'Credit Card', 'Successful'),
    (23, 1024, '2026-11-20', 99.00, 'PayPal', 'Successful'),
    (24, 1026, '2026-11-23', 75.00, 'Debit Card', 'Successful'),
    (25, 1027, '2026-11-24', 52.00, 'Credit Card', 'Failed'),
    (26, 1028, '2026-11-25', 89.00, 'Credit Card', 'Successful'),
    (27, 9999, '2026-11-26', 120.00, 'Bank Transfer', 'Successful');

INSERT INTO returns (
    return_id, order_item_id, customer_id, return_date, quantity, refund_amount, reason
) VALUES
    (1, 2, 1, '2026-01-25', 1, 35.00, 'Damaged'),
    (2, 2, 1, '2026-01-27', 1, 35.00, 'Damaged'),
    (3, 13, 2, '2026-03-29', 1, 80.10, 'Changed mind'),
    (4, 19, 4, '2026-08-15', 1, 65.00, 'Wrong item'),
    (5, 26, 6, '2026-09-28', 1, 249.00, 'Damaged'),
    (6, 28, 6, '2026-10-28', 2, 13.00, 'Changed mind'),
    (7, 41, 11, '2026-11-28', 1, 89.00, 'Wrong item');

-- Move each sequence past the explicit sample IDs so learners can insert rows.
SELECT setval(pg_get_serial_sequence('departments', 'department_id'), (SELECT MAX(department_id) FROM departments), TRUE);
SELECT setval(pg_get_serial_sequence('employees', 'employee_id'), (SELECT MAX(employee_id) FROM employees), TRUE);
SELECT setval(pg_get_serial_sequence('stores', 'store_id'), (SELECT MAX(store_id) FROM stores), TRUE);
SELECT setval(pg_get_serial_sequence('customers', 'customer_id'), (SELECT MAX(customer_id) FROM customers), TRUE);
SELECT setval(pg_get_serial_sequence('prospects', 'prospect_id'), (SELECT MAX(prospect_id) FROM prospects), TRUE);
SELECT setval(pg_get_serial_sequence('categories', 'category_id'), (SELECT MAX(category_id) FROM categories), TRUE);
SELECT setval(pg_get_serial_sequence('suppliers', 'supplier_id'), (SELECT MAX(supplier_id) FROM suppliers), TRUE);
SELECT setval(pg_get_serial_sequence('products', 'product_id'), (SELECT MAX(product_id) FROM products), TRUE);
SELECT setval(pg_get_serial_sequence('addresses', 'address_id'), (SELECT MAX(address_id) FROM addresses), TRUE);
SELECT setval(pg_get_serial_sequence('warehouses', 'warehouse_id'), (SELECT MAX(warehouse_id) FROM warehouses), TRUE);
SELECT setval(pg_get_serial_sequence('online_orders', 'order_id'), (SELECT MAX(order_id) FROM online_orders), TRUE);
SELECT setval(pg_get_serial_sequence('store_orders', 'sale_id'), (SELECT MAX(sale_id) FROM store_orders), TRUE);
SELECT setval(pg_get_serial_sequence('order_items', 'order_item_id'), (SELECT MAX(order_item_id) FROM order_items), TRUE);
SELECT setval(pg_get_serial_sequence('payments', 'payment_id'), (SELECT MAX(payment_id) FROM payments), TRUE);
SELECT setval(pg_get_serial_sequence('returns', 'return_id'), (SELECT MAX(return_id) FROM returns), TRUE);

COMMIT;


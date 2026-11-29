-- SQL Scenario Practice
-- PostgreSQL 14+

BEGIN;

DROP TABLE IF EXISTS returns CASCADE;
DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS archived_orders CASCADE;
DROP TABLE IF EXISTS store_orders CASCADE;
DROP TABLE IF EXISTS online_orders CASCADE;
DROP TABLE IF EXISTS inventory CASCADE;
DROP TABLE IF EXISTS warehouses CASCADE;
DROP TABLE IF EXISTS addresses CASCADE;
DROP TABLE IF EXISTS discontinued_products CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS suppliers CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS prospects CASCADE;
DROP TABLE IF EXISTS customers CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS departments CASCADE;
DROP TABLE IF EXISTS stores CASCADE;

CREATE TABLE departments (
    department_id   SERIAL PRIMARY KEY,
    department_name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE employees (
    employee_id   SERIAL PRIMARY KEY,
    full_name     VARCHAR(120) NOT NULL,
    manager_id    INTEGER REFERENCES employees(employee_id),
    department_id INTEGER REFERENCES departments(department_id),
    hire_date     DATE NOT NULL
);

CREATE TABLE stores (
    store_id   SERIAL PRIMARY KEY,
    store_name VARCHAR(100) NOT NULL,
    city       VARCHAR(80) NOT NULL,
    state      CHAR(2) NOT NULL
);

CREATE TABLE customers (
    customer_id             SERIAL PRIMARY KEY,
    full_name               VARCHAR(120) NOT NULL,
    email                   VARCHAR(160) NOT NULL UNIQUE,
    city                    VARCHAR(80) NOT NULL,
    state                   CHAR(2) NOT NULL,
    country                 VARCHAR(80) NOT NULL DEFAULT 'United States',
    signup_date             DATE NOT NULL,
    customer_status         VARCHAR(20) NOT NULL CHECK (customer_status IN ('Active', 'Inactive')),
    referred_by_customer_id INTEGER REFERENCES customers(customer_id)
);

CREATE TABLE prospects (
    prospect_id SERIAL PRIMARY KEY,
    full_name   VARCHAR(120) NOT NULL,
    email       VARCHAR(160) NOT NULL,
    city        VARCHAR(80) NOT NULL,
    state       CHAR(2) NOT NULL,
    lead_source VARCHAR(50) NOT NULL,
    created_at  DATE NOT NULL
);

CREATE TABLE categories (
    category_id   SERIAL PRIMARY KEY,
    category_name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE suppliers (
    supplier_id   SERIAL PRIMARY KEY,
    supplier_name VARCHAR(120) NOT NULL,
    country       VARCHAR(80) NOT NULL
);

CREATE TABLE products (
    product_id     SERIAL PRIMARY KEY,
    product_name   VARCHAR(140) NOT NULL,
    category_id    INTEGER REFERENCES categories(category_id),
    supplier_id    INTEGER REFERENCES suppliers(supplier_id),
    unit_price     NUMERIC(10, 2) NOT NULL CHECK (unit_price >= 0),
    stock_quantity INTEGER NOT NULL CHECK (stock_quantity >= 0),
    is_active      BOOLEAN NOT NULL DEFAULT TRUE,
    launched_at    DATE NOT NULL
);

CREATE TABLE discontinued_products (
    product_id        INTEGER PRIMARY KEY,
    product_name      VARCHAR(140) NOT NULL,
    category_id       INTEGER REFERENCES categories(category_id),
    last_unit_price   NUMERIC(10, 2) NOT NULL CHECK (last_unit_price >= 0),
    discontinued_date DATE NOT NULL
);

CREATE TABLE addresses (
    address_id   SERIAL PRIMARY KEY,
    customer_id  INTEGER NOT NULL REFERENCES customers(customer_id),
    address_type VARCHAR(20) NOT NULL CHECK (address_type IN ('Home', 'Work', 'Other')),
    street       VARCHAR(160) NOT NULL,
    city         VARCHAR(80) NOT NULL,
    state        CHAR(2) NOT NULL,
    country      VARCHAR(80) NOT NULL DEFAULT 'United States'
);

CREATE TABLE warehouses (
    warehouse_id   SERIAL PRIMARY KEY,
    warehouse_name VARCHAR(100) NOT NULL,
    city           VARCHAR(80) NOT NULL
);

CREATE TABLE inventory (
    product_id       INTEGER NOT NULL REFERENCES products(product_id),
    warehouse_id     INTEGER NOT NULL REFERENCES warehouses(warehouse_id),
    quantity_on_hand INTEGER NOT NULL CHECK (quantity_on_hand >= 0),
    reorder_level    INTEGER NOT NULL CHECK (reorder_level >= 0),
    PRIMARY KEY (product_id, warehouse_id)
);

CREATE TABLE online_orders (
    order_id            SERIAL PRIMARY KEY,
    customer_id         INTEGER NOT NULL REFERENCES customers(customer_id),
    employee_id         INTEGER REFERENCES employees(employee_id),
    shipping_address_id INTEGER REFERENCES addresses(address_id),
    order_date          DATE NOT NULL,
    status              VARCHAR(20) NOT NULL CHECK (status IN ('Pending', 'Paid', 'Completed', 'Cancelled', 'Refunded')),
    total_amount        NUMERIC(12, 2) NOT NULL CHECK (total_amount >= 0),
    shipped_date        DATE,
    CHECK (shipped_date IS NULL OR shipped_date >= order_date)
);

CREATE TABLE store_orders (
    sale_id      SERIAL PRIMARY KEY,
    customer_id  INTEGER REFERENCES customers(customer_id),
    employee_id  INTEGER REFERENCES employees(employee_id),
    store_id     INTEGER NOT NULL REFERENCES stores(store_id),
    sale_date    DATE NOT NULL,
    status       VARCHAR(20) NOT NULL CHECK (status IN ('Reserved', 'Completed', 'Cancelled', 'Refunded')),
    total_amount NUMERIC(12, 2) NOT NULL CHECK (total_amount >= 0)
);

CREATE TABLE archived_orders (
    order_id      INTEGER PRIMARY KEY,
    customer_id   INTEGER REFERENCES customers(customer_id),
    order_date    DATE NOT NULL,
    status        VARCHAR(20) NOT NULL CHECK (status IN ('Pending', 'Paid', 'Reserved', 'Completed', 'Cancelled', 'Refunded')),
    sales_channel VARCHAR(20) NOT NULL CHECK (sales_channel IN ('Online', 'Store')),
    total_amount  NUMERIC(12, 2) NOT NULL CHECK (total_amount >= 0)
);

CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id      INTEGER NOT NULL REFERENCES online_orders(order_id),
    product_id    INTEGER NOT NULL REFERENCES products(product_id),
    quantity      INTEGER NOT NULL CHECK (quantity > 0),
    unit_price    NUMERIC(10, 2) NOT NULL CHECK (unit_price >= 0),
    discount_pct  NUMERIC(5, 2) NOT NULL DEFAULT 0 CHECK (discount_pct BETWEEN 0 AND 100)
);

-- order_id is intentionally not constrained. One imported orphan record is
-- included in the seed data for a data-quality/FULL OUTER JOIN exercise.
CREATE TABLE payments (
    payment_id     SERIAL PRIMARY KEY,
    order_id       INTEGER NOT NULL,
    payment_date   DATE NOT NULL,
    amount         NUMERIC(12, 2) NOT NULL CHECK (amount >= 0),
    payment_method VARCHAR(30) NOT NULL,
    status         VARCHAR(20) NOT NULL CHECK (status IN ('Successful', 'Failed', 'Refunded'))
);

CREATE TABLE returns (
    return_id     SERIAL PRIMARY KEY,
    order_item_id INTEGER NOT NULL REFERENCES order_items(order_item_id),
    customer_id   INTEGER NOT NULL REFERENCES customers(customer_id),
    return_date   DATE NOT NULL,
    quantity      INTEGER NOT NULL CHECK (quantity > 0),
    refund_amount NUMERIC(12, 2) NOT NULL CHECK (refund_amount >= 0),
    reason        VARCHAR(120) NOT NULL
);

CREATE INDEX idx_customers_state ON customers(state);
CREATE INDEX idx_online_orders_customer_date ON online_orders(customer_id, order_date);
CREATE INDEX idx_online_orders_status_date ON online_orders(status, order_date);
CREATE INDEX idx_store_orders_customer_date ON store_orders(customer_id, sale_date);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_order_items_product ON order_items(product_id);
CREATE INDEX idx_payments_order ON payments(order_id);

COMMIT;


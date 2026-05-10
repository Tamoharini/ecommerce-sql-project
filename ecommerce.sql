-- ============================================================
--  E-COMMERCE DATABASE MANAGEMENT SYSTEM
--  MySQL Script â€” Database, Tables, Data & Queries
-- ============================================================
-- ============================================================
-- SECTION 1: DATABASE CREATION
-- ============================================================
-- Create the ecommerce database if it doesn't already exist
CREATE DATABASE IF NOT EXISTS ecommerce;
-- Select the ecommerce database for all subsequent operations
USE ecommerce;
-- ============================================================
-- SECTION 2: TABLE CREATION
-- ============================================================
-- Create the 'customers' table to store customer information
CREATE TABLE IF NOT EXISTS customers (
    id      INT           NOT NULL AUTO_INCREMENT,  -- Unique customer ID (PK)
    name    VARCHAR(100)  NOT NULL,                 -- Customer's full name
    email   VARCHAR(150)  NOT NULL UNIQUE,          -- Customer's unique email
    address VARCHAR(255)  NOT NULL,                 -- Customer's address
    PRIMARY KEY (id)
);
-- Create the 'products' table to store product catalog
CREATE TABLE IF NOT EXISTS products (
    id          INT            NOT NULL AUTO_INCREMENT, -- Unique product ID (PK)
    name        VARCHAR(100)   NOT NULL,                -- Product name
    price       DECIMAL(10,2)  NOT NULL,                -- Product price
    description TEXT,                                   -- Product description
    PRIMARY KEY (id)
);

-- Create the 'orders' table to store customer orders
-- References customers(id) via foreign key
CREATE TABLE IF NOT EXISTS orders (
    id            INT            NOT NULL AUTO_INCREMENT, -- Unique order ID (PK)
    customer_id   INT            NOT NULL,                -- FK â†’ customers.id
    order_date    DATE           NOT NULL,                -- Date the order was placed
    total_amount  DECIMAL(10,2)  NOT NULL,                -- Total value of the order
    PRIMARY KEY (id),
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers (id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
-- ============================================================
-- SECTION 3: SAMPLE DATA INSERTION
-- ============================================================
-- Insert sample customers
INSERT INTO customers (name, email, address) VALUES
    ('Alice Johnson',  'alice@example.com',  '123 Maple Street, NY'),
    ('Bob Smith',      'bob@example.com',    '456 Oak Avenue, CA'),
    ('Carol White',    'carol@example.com',  '789 Pine Road, TX'),
    ('David Brown',    'david@example.com',  '321 Elm Court, FL'),
    ('Eva Martinez',   'eva@example.com',    '654 Cedar Lane, WA');
-- Insert sample products
INSERT INTO products (name, price, description) VALUES
    ('Product A', 29.99,  'High-quality Product A for everyday use'),
    ('Product B', 79.99,  'Premium Product B with extended warranty'),
    ('Product C', 49.99,  'Versatile Product C suitable for all ages'),
    ('Product D', 120.00, 'Professional-grade Product D'),
    ('Product E', 15.50,  'Budget-friendly Product E');
-- Insert sample orders (mix of recent and older dates)
INSERT INTO orders (customer_id, order_date, total_amount) VALUES
    (1, CURDATE() - INTERVAL 5  DAY, 159.99),  -- Alice  â€” recent order
    (2, CURDATE() - INTERVAL 10 DAY,  79.99),  -- Bob    â€” recent order
    (3, CURDATE() - INTERVAL 45 DAY,  49.99),  -- Carol  â€” older order
    (1, CURDATE() - INTERVAL 20 DAY, 200.00),  -- Alice  â€” recent second order
    (4, CURDATE() - INTERVAL 3  DAY,  29.99),  -- David  â€” recent order
    (5, CURDATE() - INTERVAL 60 DAY, 120.00),  -- Eva    â€” older order
    (2, CURDATE() - INTERVAL 15 DAY, 175.50);  -- Bob    â€” recent second order
-- ============================================================
-- SECTION 4: NORMALIZATION â€” ORDER ITEMS TABLE
-- (Done early so later queries can reference it)
-- ============================================================
-- Create 'order_items' to link orders â†” products (many-to-many)
-- This normalizes the relationship and removes product coupling from orders
CREATE TABLE IF NOT EXISTS order_items (
    id          INT            NOT NULL AUTO_INCREMENT, -- Unique line-item ID (PK)
    order_id    INT            NOT NULL,                -- FK â†’ orders.id
    product_id  INT            NOT NULL,                -- FK â†’ products.id
    quantity    INT            NOT NULL DEFAULT 1,      -- Number of units ordered
    unit_price  DECIMAL(10,2)  NOT NULL,                -- Price at time of purchase
    PRIMARY KEY (id),
    CONSTRAINT fk_items_order
        FOREIGN KEY (order_id)   REFERENCES orders   (id) ON DELETE CASCADE,
    CONSTRAINT fk_items_product
        FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE RESTRICT
);
-- Populate order_items with sample line items
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (1, 1, 2, 29.99),  -- Order 1: 2Ã— Product A
    (1, 2, 1, 79.99),  -- Order 1: 1Ã— Product B  â†’ total â‰ˆ 139.97 (demo data)
    (2, 2, 1, 79.99),  -- Order 2: 1Ã— Product B
    (3, 3, 1, 49.99),  -- Order 3: 1Ã— Product C
    (4, 4, 1,120.00),  -- Order 4: 1Ã— Product D
    (4, 1, 2, 29.99),  -- Order 4: 2Ã— Product A
    (5, 1, 1, 29.99),  -- Order 5: 1Ã— Product A
    (6, 4, 1,120.00),  -- Order 6: 1Ã— Product D
    (7, 2, 1, 79.99),  -- Order 7: 1Ã— Product B
    (7, 3, 1, 49.99),  -- Order 7: 1Ã— Product C
    (7, 5, 3, 15.50);  -- Order 7: 3Ã— Product E
-- ============================================================
-- SECTION 5: SCHEMA ALTERATIONS
-- ============================================================
-- Query 8 â€” Add a 'discount' column to the products table
-- Stores an optional percentage discount (0.00â€“100.00)
ALTER TABLE products
    ADD COLUMN discount DECIMAL(5,2) DEFAULT 0.00
        COMMENT 'Discount percentage applied to this product';
-- ============================================================
-- SECTION 6: DATA UPDATE
-- ============================================================
-- Query 7 â€” Update the price of 'Product C' to 45.00
UPDATE products
SET    price = 45.00
WHERE  id =3 ;
-- ============================================================
-- SECTIOcustomersnameaddressPRIMARYN 7: SELECT QUERIES
-- ============================================================
-- ----------------------------------------------------------
-- Query 1: Retrieve all customers who placed an order
--          in the last 30 days
-- ----------------------------------------------------------
SELECT DISTINCT
    c.id,
    c.name,
    c.email,
    c.address
FROM   customers c
JOIN   orders    o ON o.customer_id = c.id
WHERE  o.order_date >= CURDATE() - INTERVAL 30 DAY;
-- ----------------------------------------------------------
-- Query 2: Total amount of all orders placed by each customer
-- ----------------------------------------------------------
SELECT
    c.id,
    c.name                        AS customer_name,
    COUNT(o.id)                   AS total_orders,
    SUM(o.total_amount)           AS total_spent,
    AVG(o.total_amount)           AS average_order_value
FROM   customers c
LEFT JOIN orders o ON o.customer_id = c.id
GROUP BY c.id, c.name
ORDER BY total_spent DESC;
-- ----------------------------------------------------------
-- Query 3: Retrieve the top 3 products with the highest price
-- ----------------------------------------------------------
SELECT
    id,
    name,
    price,
    description
FROM   products
ORDER BY price DESC
LIMIT  3;
-- ----------------------------------------------------------
-- Query 4: Get the names of customers who have ordered
--          'Product A' (via order_items)
-- ----------------------------------------------------------
SELECT DISTINCT
    c.id,
    c.name        AS customer_name,
    c.email
FROM   customers   c
JOIN   orders      o  ON o.customer_id  = c.id
JOIN   order_items oi ON oi.order_id    = o.id
JOIN   products    p  ON p.id           = oi.product_id
WHERE  p.name = 'Product A';
-- ----------------------------------------------------------
-- Query 5: Join orders and customers â€” return customer name
--          and order date for every order
-- ----------------------------------------------------------
SELECT
    o.id             AS order_id,
    c.name           AS customer_name,
    o.order_date,
    o.total_amount
FROM   orders    o
JOIN   customers c ON c.id = o.customer_id
ORDER BY o.order_date DESC;
-- ----------------------------------------------------------
-- Query 6: Retrieve orders with a total amount > 150.00
-- ----------------------------------------------------------
SELECT
    o.id              AS order_id,
    c.name            AS customer_name,
    o.order_date,
    o.total_amount
FROM   orders    o
JOIN   customers c ON c.id = o.customer_id
WHERE  o.total_amount > 150.00
ORDER BY o.total_amount DESC;
-- ----------------------------------------------------------
-- Query 7: Retrieve the average total amount of all orders
-- ----------------------------------------------------------
SELECT
    COUNT(*)              AS total_orders,
    MIN(total_amount)     AS min_order,
    MAX(total_amount)     AS max_order,
    AVG(total_amount)     AS average_order_total,
    SUM(total_amount)     AS grand_total
FROM   orders;
-- ============================================================
-- END OF SCRIPT
-- ============================================================
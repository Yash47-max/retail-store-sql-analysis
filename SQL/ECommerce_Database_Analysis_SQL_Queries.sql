/*==========================================================
          E-COMMERCE DATABASE ANALYSIS USING MYSQL

Author      : Yash Ramesh Khedekar
Database    : retail_store
Platform    : MySQL Workbench 8.0
Project     : Data Analytics Portfolio

Description :
This project demonstrates SQL concepts by solving
42 real-world business queries using an E-Commerce
Database.
==========================================================*/

-- Retrieve customer names and emails for email marketing?
Create database retail_store;

-- View complete product catalog with all available details?
Use retail_store;

CREATE TABLE customers (
customer_id INT PRIMARY KEY AUTO_INCREMENT,
name VARCHAR(100) NOT NULL,
email VARCHAR(100) NOT NULL UNIQUE,
phone VARCHAR(15),
created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE products (
product_id INT PRIMARY KEY AUTO_INCREMENT,
name VARCHAR(100) NOT NULL,
category VARCHAR(50) NOT NULL,
price DECIMAL(10,2) NOT NULL,
stock_quantity INT NOT NULL DEFAULT 0,
added_on DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE orders (
order_id INT PRIMARY KEY AUTO_INCREMENT,
customer_id INT,
order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
status VARCHAR(20) DEFAULT 'Pending',
total_amount DECIMAL(10,2),
FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
CREATE TABLE order_items (
order_item_id INT PRIMARY KEY AUTO_INCREMENT,
order_id INT,
product_id INT,
quantity INT NOT NULL CHECK (quantity > 0),
item_price DECIMAL(10,2) NOT NULL,
FOREIGN KEY (order_id) REFERENCES orders(order_id),
FOREIGN KEY (product_id) REFERENCES products(product_id)
);
CREATE TABLE payments (
payment_id INT PRIMARY KEY AUTO_INCREMENT,
order_id INT,
payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
amount_paid DECIMAL(10,2) NOT NULL CHECK (amount_paid > 0),
method VARCHAR(20) NOT NULL,
FOREIGN KEY (order_id) REFERENCES orders(order_id)
);
CREATE TABLE product_reviews (
review_id INT PRIMARY KEY AUTO_INCREMENT,
product_id INT,
customer_id INT,
rating INT NOT NULL,
review_text TEXT,
review_date DATETIME DEFAULT CURRENT_TIMESTAMP,
FOREIGN KEY (product_id) REFERENCES products(product_id),
FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
USE retail_store;

SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM products;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM order_items;
SELECT COUNT(*) FROM payments;
SELECT COUNT(*) FROM product_reviews;

SELECT name, email
FROM customers;

Select * From 
products;

-- List all unique product categories?
Select DISTINCT category
From products;

-- Show all products priced above ₹1,000?
Select *
From products
where price > 1000;

-- Display products within a mid-range price bracket (₹2,000 to ₹5,000)?
Select *
from products
where price between 2000 and 5000;

-- Fetch data for specific customer IDs (e.g., from loyalty program list)?
Select *
From customers
where customer_id IN (2 ,3 ,7);

-- Identify customers whose names start with the letter ‘A’?
SELECT *
FROM customers
WHERE name LIKE 'A%';

-- List electronics products priced under ₹3,000?
SELECT *
FROM products
WHERE category = 'Electronics'
  AND price < 3000;
  
-- Display product names and prices in descending order of price?
SELECT name, price
FROM products
ORDER BY price DESC;

-- Display product names and prices, sorted by price and then by name?
SELECT name, price
FROM products
ORDER BY price DESC, name ASC;

Use retail_store;

-- Retrieve orders where customer information is missing (possibly due to data migration or deletion)?
SELECT o.*
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Display customer names and emails using column aliases for frontend readability?
SELECT
    name AS "Customer Name",
    email AS "Email Address"
FROM customers;

-- Calculate total value per item ordered by multiplying quantity and item price?
SELECT
    order_id,
    product_id,
    quantity,
    item_price,
    quantity * item_price AS total_value
FROM order_items;

-- Combine customer name and phone number in a single column?
SELECT
    CONCAT(name, ' - ', phone) AS customer_contact
FROM customers;

-- Extract only the date part from order timestamps for date-wise reporting?
SELECT
    order_id,
    DATE(order_date) AS order_date
FROM orders;

-- List products that do not have any stock left?
SELECT *
FROM products
WHERE stock_quantity = 0;

-- Count the total number of orders placed?
SELECT COUNT(*) AS total_orders
FROM orders;

-- Calculate the total revenue collected from all orders?
SELECT SUM(total_amount) AS total_revenue
FROM orders;

-- Calculate the average order value?
SELECT AVG(total_amount) AS average_order_value
FROM orders;

-- Count the number of customers who have placed at least one order?
SELECT COUNT(DISTINCT customer_id) AS active_customers
FROM orders
WHERE customer_id IS NOT NULL;

-- Find the number of orders placed by each customer?
SELECT
    customer_id,
    COUNT(*) AS total_orders
FROM orders
GROUP BY customer_id;

-- Find total sales amount made by each customer?
SELECT
    customer_id,
    SUM(total_amount) AS total_sales
FROM orders
GROUP BY customer_id;

-- List the number of products sold per category?
SELECT
    p.category,
    SUM(oi.quantity) AS products_sold
FROM products p
JOIN order_items oi
    ON p.product_id = oi.product_id
GROUP BY p.category;

-- Find the average item price per category?
SELECT
    category,
    AVG(price) AS average_item_price
FROM products
GROUP BY category;

-- Show number of orders placed per day?
SELECT
    DATE(order_date) AS order_day,
    COUNT(*) AS total_orders
FROM orders
GROUP BY DATE(order_date)
ORDER BY order_day;

-- List total payments received per payment method?
SELECT
    method AS payment_method,
    SUM(amount_paid) AS total_payments
FROM payments
GROUP BY method;

-- Retrieve order details along with the customer name (INNER JOIN)?
SELECT
    o.order_id,
    o.customer_id,
    c.name AS customer_name,
    o.order_date,
    o.total_amount
FROM orders o
INNER JOIN customers c
    ON o.customer_id = c.customer_id;
    
-- Get list of products that have been sold (INNER JOIN with order_items)?
    SELECT
    p.product_id,
    p.name,
    oi.order_id,
    oi.quantity,
    oi.item_price
FROM products p
INNER JOIN order_items oi
    ON p.product_id = oi.product_id;
 
 -- List all orders with their payment method (INNER JOIN)?
    SELECT
    o.order_id,
    o.customer_id,
    o.order_date,
    o.total_amount,
    p.method AS payment_method
FROM orders o
INNER JOIN payments p
    ON o.order_id = p.order_id;
    
-- Get list of customers and their orders (LEFT JOIN)?
    SELECT
    c.customer_id,
    c.name AS customer_name,
    o.order_id,
    o.order_date,
    o.total_amount
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id;

-- List all products along with order item quantity (LEFT JOIN)?    
SELECT
    p.product_id,
    p.name AS product_name,
    oi.order_id,
    oi.quantity
FROM products p
LEFT JOIN order_items oi
ON p.product_id = oi.product_id;
    
-- List all payments including those with no matching orders (RIGHT JOIN)?
SELECT
    p.payment_id,
    p.order_id,
    p.payment_date,
    p.amount_paid,
    p.method
FROM orders o
RIGHT JOIN payments p
    ON o.order_id = p.order_id;

-- Combine data from three tables: customer, order, and payment?    
SELECT
    c.customer_id,
    c.name AS customer_name,
    o.order_id,
    o.order_date,
    o.total_amount,
    p.payment_id,
    p.amount_paid,
    p.method AS payment_method
FROM customers c
INNER JOIN orders o
    ON c.customer_id = o.customer_id
INNER JOIN payments p
    ON o.order_id = p.order_id;

-- List all products priced above the average product price?  
SELECT
    product_id,
    name,
    category,
    price
FROM products
WHERE price > (
    SELECT AVG(price)
    FROM products
);

-- Find customers who have placed at least one order?
SELECT *
FROM customers
WHERE customer_id IN (
    SELECT DISTINCT customer_id
    FROM orders
    WHERE customer_id IS NOT NULL
);

-- Show orders whose total amount is above the average for that customer?
SELECT
    o.order_id,
    o.customer_id,
    o.order_date,
    o.total_amount
FROM orders o
WHERE o.total_amount > (
    SELECT AVG(o2.total_amount)
    FROM orders o2
    WHERE o2.customer_id = o.customer_id
);

-- Display customers who haven’t placed any orders?
SELECT
    c.customer_id,
    c.name,
    c.email
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Show products that were never ordered?
SELECT
    p.product_id,
    p.name,
    p.category,
    p.price,
    p.stock_quantity
FROM products p
LEFT JOIN order_items oi
    ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;

-- Show highest value order per customer?
SELECT
    o.order_id,
    o.customer_id,
    o.order_date,
    o.total_amount
FROM orders o
WHERE o.total_amount = (
    SELECT MAX(o2.total_amount)
    FROM orders o2
    WHERE o2.customer_id = o.customer_id
);

-- Highest Order Per Customer (Including Names)?
SELECT
    c.name AS customer_name,
    o.order_id,
    o.order_date,
    o.total_amount
FROM customers c
INNER JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.total_amount = (
    SELECT MAX(o2.total_amount)
    FROM orders o2
    WHERE o2.customer_id = o.customer_id
);

-- List all customers who have either placed an order or written a product review?
SELECT customer_id, name, email
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM orders
    WHERE customer_id IS NOT NULL
)
OR customer_id IN (
    SELECT customer_id
    FROM product_reviews
    WHERE customer_id IS NOT NULL
);

-- List all customers who have placed an order as well as reviewed a product [intersect not supported]?
SELECT
    c.customer_id,
    c.name,
    c.email
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
)
AND EXISTS (
    SELECT 1
    FROM product_reviews r
    WHERE r.customer_id = c.customer_id
);


  
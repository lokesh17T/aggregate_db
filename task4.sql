create database elevatelabs;
use elevatelabs;



-- =========================
-- 1. CREATE TABLES
-- =========================
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(50),
    city VARCHAR(50)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    total_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_details (
    order_detail_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50),
    category VARCHAR(50)
);

CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50),
    department_id INT,
    job_role VARCHAR(50),
    salary DECIMAL(10,2)
);

CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(50)
);

-- =========================
-- 2. INSERT SAMPLE DATA
-- =========================

-- Customers
INSERT INTO customers VALUES
(1, 'Ravi Kumar', 'Hyderabad'),
(2, 'Priya Sharma', 'Bangalore'),
(3, 'Amit Verma', 'Chennai');

-- Orders
INSERT INTO orders VALUES
(101, 1, '2025-08-01', 5000.00),
(102, 1, '2025-08-05', 2500.00),
(103, 2, '2025-08-02', 8000.00),
(104, 3, '2025-08-06', 3000.00);

-- Order Details
INSERT INTO order_details VALUES
(1, 101, 201, 2, 2000.00),
(2, 101, 202, 1, 1000.00),
(3, 102, 203, 5, 500.00),
(4, 103, 201, 4, 2000.00),
(5, 104, 204, 3, 1000.00);

-- Products
INSERT INTO products VALUES
(201, 'Laptop', 'Electronics'),
(202, 'Headphones', 'Electronics'),
(203, 'Notebook', 'Stationery'),
(204, 'Chair', 'Furniture');

-- Employees
INSERT INTO employees VALUES
(1, 'Sunil', 10, 'Manager', 75000.00),
(2, 'Anita', 20, 'Developer', 55000.00),
(3, 'Ramesh', 20, 'Developer', 60000.00),
(4, 'Sita', 10, 'HR', 45000.00);

-- Departments
INSERT INTO departments VALUES
(10, 'Administration'),
(20, 'IT');

-- =========================
-- 3. TOUGH QUERIES
-- =========================

-- 1. Total amount spent by each customer
SELECT c.customer_id, c.customer_name, SUM(o.total_amount) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC;

-- 2. Customers who spent above the average total spending
SELECT customer_id, customer_name, SUM(total_amount) AS total_spent
FROM customers
JOIN orders USING (customer_id)
GROUP BY customer_id, customer_name
HAVING SUM(total_amount) > (
    SELECT AVG(total_amount) FROM orders
);




-- 3. Top-selling product by quantity
SELECT p.product_id, p.product_name, SUM(od.quantity) AS total_quantity
FROM products p
JOIN order_details od ON p.product_id = od.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_quantity DESC
LIMIT 1;

-- 4. Monthly revenue trend
SELECT DATE_FORMAT(order_date, '%Y-%m') AS month, SUM(total_amount) AS monthly_revenue
FROM orders
GROUP BY month
ORDER BY month;

-- 5. Department with the highest average salary
SELECT d.department_name, AVG(e.salary) AS avg_salary
FROM employees e
JOIN departments d ON e.department_id = d.department_id
GROUP BY d.department_name
ORDER BY avg_salary DESC
LIMIT 1;

-- 6. Employees earning more than average in their department
SELECT e.emp_name, d.department_name, e.salary
FROM employees e
JOIN departments d ON e.department_id = d.department_id
WHERE e.salary > (
    SELECT AVG(salary) 
    FROM employees 
    WHERE department_id = e.department_id
);

-- 7. Products that were never ordered
SELECT product_name
FROM products
WHERE product_id NOT IN (
    SELECT DISTINCT product_id FROM order_details
);

-- 8. Customer with the highest number of orders
SELECT c.customer_id, c.customer_name, COUNT(o.order_id) AS order_count
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY order_count DESC
LIMIT 1;

-- 9. Highest single order value
SELECT o.order_id, c.customer_name, o.total_amount
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.total_amount DESC
LIMIT 1;

-- 10. Average quantity per product category
SELECT p.category, ROUND(AVG(od.quantity), 2) AS avg_qty
FROM products p
JOIN order_details od ON p.product_id = od.product_id
GROUP BY p.category;

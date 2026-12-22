-- Food Delivery Analysis (SQLite)
-- PART 1: tables + sample data
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS restaurants;

CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY, name TEXT NOT NULL, city TEXT NOT NULL);
CREATE TABLE restaurants (
    restaurant_id INTEGER PRIMARY KEY, name TEXT NOT NULL, cuisine TEXT NOT NULL);
CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants,
    order_date TEXT NOT NULL,
    amount REAL NOT NULL CHECK (amount > 0),
    status TEXT NOT NULL CHECK (status IN ('Delivered','Cancelled')));

INSERT INTO customers VALUES
 (1,'Amit','Pune'),(2,'Sneha','Mumbai'),(3,'Rahul','Nagpur'),
 (4,'Priya','Pune'),(5,'Kiran','Amravati'),(6,'Neha','Mumbai');
INSERT INTO restaurants VALUES
 (1,'Spice Hub','North Indian'),(2,'Dosa Corner','South Indian'),
 (3,'Pizza Point','Italian'),(4,'Misal House','Maharashtrian');
INSERT INTO orders VALUES
 (1,1,1,'2026-01-05',450,'Delivered'),(2,2,3,'2026-01-12',620,'Delivered'),
 (3,3,4,'2026-01-20',180,'Delivered'),(4,4,2,'2026-02-02',240,'Cancelled'),
 (5,1,3,'2026-02-10',780,'Delivered'),(6,5,4,'2026-02-18',210,'Delivered'),
 (7,2,1,'2026-02-25',530,'Delivered'),(8,6,2,'2026-03-03',300,'Delivered'),
 (9,3,1,'2026-03-09',410,'Cancelled'),(10,4,3,'2026-03-15',690,'Delivered'),
 (11,1,4,'2026-03-22',260,'Delivered'),(12,2,3,'2026-03-28',850,'Delivered');

-- PART 2: REPORT QUERIES
-- 1. Overall summary
SELECT COUNT(*) AS total_orders, SUM(amount) AS revenue,
           ROUND(AVG(amount),2) AS avg_order
    FROM orders WHERE status='Delivered';

-- 2. Revenue by city
SELECT c.city, COUNT(*) AS orders, SUM(o.amount) AS revenue
    FROM orders o JOIN customers c USING (customer_id)
    WHERE o.status='Delivered'
    GROUP BY c.city ORDER BY revenue DESC;

-- 3. Restaurant ranking
SELECT r.name, SUM(o.amount) AS revenue,
           RANK() OVER (ORDER BY SUM(o.amount) DESC) AS position
    FROM orders o JOIN restaurants r USING (restaurant_id)
    WHERE o.status='Delivered'
    GROUP BY r.restaurant_id ORDER BY position;

-- 4. Monthly growth
WITH m AS (
        SELECT strftime('%Y-%m', order_date) AS month, SUM(amount) AS revenue
        FROM orders WHERE status='Delivered' GROUP BY month)
    SELECT month, revenue,
           COALESCE(ROUND((revenue - LAG(revenue) OVER (ORDER BY month)) * 100.0
                 / LAG(revenue) OVER (ORDER BY month), 1), '-') AS growth_pct
    FROM m ORDER BY month;

-- 5. Cancellation rate by cuisine
SELECT r.cuisine,
           ROUND(100.0 * SUM(o.status='Cancelled') / COUNT(*), 1) AS cancel_pct
    FROM orders o JOIN restaurants r USING (restaurant_id)
    GROUP BY r.cuisine ORDER BY cancel_pct DESC;

-- 6. Repeat customers
SELECT c.name, COUNT(*) AS orders, SUM(o.amount) AS spent
    FROM orders o JOIN customers c USING (customer_id)
    WHERE o.status='Delivered'
    GROUP BY c.customer_id HAVING COUNT(*) > 1 ORDER BY spent DESC;

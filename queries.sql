-- queries.sql : Retail Sales Analysis (SQLite)
-- Revenue formula everywhere: quantity * unit_price * (1 - discount/100)

-- Q1: Total revenue
SELECT ROUND(SUM(quantity * unit_price * (1 - discount / 100.0)), 2) AS total_revenue
FROM order_items;

-- Q2: Revenue by category
SELECT p.category,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount / 100.0)), 2) AS revenue
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY revenue DESC;

-- Q3: Revenue by customer segment (with number of orders)
SELECT c.segment,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount / 100.0)), 2) AS revenue
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.segment
ORDER BY revenue DESC;

-- Q4: Monthly revenue
SELECT strftime('%Y-%m', o.order_date) AS month,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount / 100.0)), 2) AS revenue
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
GROUP BY month
ORDER BY month;

-- Q5: Orders and revenue by status (Completed / Returned / Cancelled)
SELECT o.status,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount / 100.0)), 2) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.status
ORDER BY orders DESC;

-- Q6: Completed revenue only (revenue actually collected)
SELECT ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount / 100.0)), 2) AS completed_revenue
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
WHERE o.status = 'Completed';

-- Q7: Top 5 products by revenue
SELECT p.product_name,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount / 100.0)), 2) AS revenue
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC
LIMIT 5;

-- Q8: Average order value
SELECT ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount / 100.0)) / COUNT(DISTINCT oi.order_id), 2) AS avg_order_value
FROM order_items oi;

-- Q9: Revenue by payment method
SELECT o.payment_method,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount / 100.0)), 2) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.payment_method
ORDER BY revenue DESC;

-- Q10: Top 10 customers by revenue
SELECT c.full_name, c.city, c.segment,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount / 100.0)), 2) AS revenue
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.full_name, c.city, c.segment
ORDER BY revenue DESC
LIMIT 10;

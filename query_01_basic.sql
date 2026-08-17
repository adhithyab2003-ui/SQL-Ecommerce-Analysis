-- ============================================
-- TIER 1: BASIC QUERIES
-- E-commerce SQL Analysis (Olist Dataset)
-- ============================================

-- Query 1: Total orders
SELECT COUNT(*) FROM orders;

-- Query 2: Orders by status
SELECT order_status, COUNT(*) AS total
FROM orders
GROUP BY order_status
ORDER BY total DESC;

-- Query 3: Total revenue
SELECT ROUND(SUM(price + freight_value), 2) AS total_revenue
FROM order_items;

-- Query 4: Average order value
SELECT ROUND(AVG(order_total), 2) AS avg_order_value
FROM (
    SELECT order_id, SUM(price + freight_value) AS order_total
    FROM order_items
    GROUP BY order_id
);

-- Query 5: Top 10 product categories by order count
SELECT product_category_name, COUNT(*) AS total_items
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY product_category_name
ORDER BY total_items DESC
LIMIT 10;

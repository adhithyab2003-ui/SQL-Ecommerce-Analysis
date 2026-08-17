-- ============================================
-- TIER 2: JOINS
-- E-commerce SQL Analysis (Olist Dataset)
-- ============================================

-- Query 1: Revenue by product category (English names)
SELECT t.product_category_name_english, ROUND(SUM(oi.price), 2) AS revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN product_category_name_translation t ON p.product_category_name = t.product_category_name
GROUP BY t.product_category_name_english
ORDER BY revenue DESC
LIMIT 10;

-- Query 2: Revenue by customer state
SELECT c.customer_state, ROUND(SUM(oi.price), 2) AS revenue
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY revenue DESC;

-- Query 3: Average delivery time (days) by state
SELECT c.customer_state,
       ROUND(AVG(julianday(o.order_delivered_customer_date) - julianday(o.order_purchase_timestamp)), 1) AS avg_delivery_days
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY avg_delivery_days DESC;

-- Query 4: Late deliveries — does delay affect review score?
SELECT
    CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
         THEN 'Late' ELSE 'On Time' END AS delivery_status,
    ROUND(AVG(r.review_score), 2) AS avg_review_score,
    COUNT(*) AS total_orders
FROM orders o
JOIN order_reviews r ON o.order_id = r.order_id
WHERE o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery_status;

-- Query 5: Payment method popularity
SELECT payment_type, COUNT(*) AS total_uses, ROUND(AVG(payment_installments),1) AS avg_installments
FROM order_payments
GROUP BY payment_type
ORDER BY total_uses DESC;

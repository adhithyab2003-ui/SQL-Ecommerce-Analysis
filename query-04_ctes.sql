-- ============================================
-- TIER 4: CTEs (Common Table Expressions)
-- E-commerce SQL Analysis (Olist Dataset)
-- ============================================

-- Query 1: Repeat vs one-time customers, and revenue share
WITH customer_orders AS (
    SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS order_count,
           SUM(oi.price) AS total_spent
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
),
customer_type AS (
    SELECT *,
           CASE WHEN order_count > 1 THEN 'Repeat' ELSE 'One-time' END AS customer_segment
    FROM customer_orders
)
SELECT customer_segment,
       COUNT(*) AS num_customers,
       ROUND(SUM(total_spent), 2) AS total_revenue,
       ROUND(SUM(total_spent) * 100.0 / (SELECT SUM(total_spent) FROM customer_orders), 2) AS revenue_share_pct
FROM customer_type
GROUP BY customer_segment;

-- Query 2: Delivery delay buckets and their average review scores
WITH delivery_delay AS (
    SELECT o.order_id,
           julianday(o.order_delivered_customer_date) - julianday(o.order_estimated_delivery_date) AS delay_days
    FROM orders o
    WHERE o.order_delivered_customer_date IS NOT NULL
),
delay_buckets AS (
    SELECT order_id,
           CASE
               WHEN delay_days <= -7 THEN 'Very Early'
               WHEN delay_days <= 0 THEN 'On Time'
               WHEN delay_days <= 7 THEN 'Slightly Late'
               ELSE 'Very Late'
           END AS bucket
    FROM delivery_delay
)
SELECT b.bucket, ROUND(AVG(r.review_score), 2) AS avg_score, COUNT(*) AS total_orders
FROM delay_buckets b
JOIN order_reviews r ON b.order_id = r.order_id
GROUP BY b.bucket
ORDER BY avg_score DESC;

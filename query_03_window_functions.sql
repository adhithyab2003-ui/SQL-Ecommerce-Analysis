-- ============================================
-- TIER 3: WINDOW FUNCTIONS
-- E-commerce SQL Analysis (Olist Dataset)
-- ============================================

-- Query 1: Rank sellers by total revenue
SELECT seller_id, total_revenue,
       RANK() OVER (ORDER BY total_revenue DESC) AS seller_rank
FROM (
    SELECT seller_id, ROUND(SUM(price),2) AS total_revenue
    FROM order_items
    GROUP BY seller_id
);

-- Query 2: Monthly revenue with running total
SELECT month, monthly_revenue,
       ROUND(SUM(monthly_revenue) OVER (ORDER BY month), 2) AS running_total
FROM (
    SELECT strftime('%Y-%m', o.order_purchase_timestamp) AS month,
           ROUND(SUM(oi.price),2) AS monthly_revenue
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    GROUP BY month
);

-- Query 3: Month-over-month revenue growth %
SELECT month, monthly_revenue,
       ROUND(
         (monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY month))
         / LAG(monthly_revenue) OVER (ORDER BY month) * 100, 2
       ) AS mom_growth_pct
FROM (
    SELECT strftime('%Y-%m', o.order_purchase_timestamp) AS month,
           ROUND(SUM(oi.price),2) AS monthly_revenue
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    GROUP BY month
);

-- Query 4: Top 3 products per category by revenue
SELECT * FROM (
    SELECT t.product_category_name_english AS category,
           oi.product_id,
           SUM(oi.price) AS product_revenue,
           RANK() OVER (PARTITION BY t.product_category_name_english ORDER BY SUM(oi.price) DESC) AS rnk
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    JOIN product_category_name_translation t ON p.product_category_name = t.product_category_name
    GROUP BY category, oi.product_id
)
WHERE rnk <= 3;

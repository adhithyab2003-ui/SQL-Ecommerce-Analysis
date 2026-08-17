# E-commerce Sales Analysis — SQL Project

Analysis of the Olist Brazilian E-Commerce dataset using SQL (SQLite / DB Browser), covering 99,441 orders across 9 relational tables. The project progresses from basic aggregation through joins, window functions, CTEs, and query optimization to answer real business questions about revenue, delivery performance, and customer behavior.

## Tools
- SQLite (DB Browser for SQLite)
- Dataset: [Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle)

## Dataset Overview
9 relational tables: `orders`, `order_items`, `order_payments`, `order_reviews`, `customers`, `sellers`, `products`, `product_category_name_translation`, `geolocation`

| Metric | Value |
|---|---|
| Total orders | 99,441 |
| Total revenue | R$ 15,843,553.24 |
| Average order value | R$ 160.58 |

## Key Findings

### 1. Volume leader ≠ revenue leader
`cama_mesa_banho` (bed/bath/table) is the top category by order volume (11,115 items), but **`health_beauty`** is the top category by revenue (R$1.26M) — a good reminder that popularity and profitability don't always align, and category strategy should look at both metrics.

### 2. Revenue is heavily concentrated in one region
São Paulo (SP) alone generates **R$5.2M** in revenue — more than the next three states (RJ, MG, RS) combined (≈R$4.16M). The business is highly dependent on the Southeast region.

### 3. Delivery speed strongly drives customer satisfaction
| Delivery status | Avg. review score | Orders |
|---|---|---|
| Late | 2.57★ | 7,701 |
| On Time | 4.29★ | 88,658 |

A deeper breakdown by delay severity shows satisfaction degrades progressively, not just as a late/on-time binary:

| Delay bucket | Avg. review score | Orders |
|---|---|---|
| Very Early | 4.32★ | 71,339 |
| On Time | 4.20★ | 17,319 |
| Slightly Late | 3.18★ | 4,428 |
| Very Late | 1.73★ | 3,273 |

**Takeaway:** every step of delivery delay costs real satisfaction — logistics reliability is directly tied to review scores.

### 4. Customer retention is a major, underleveraged opportunity
| Segment | Customers | Revenue | Revenue Share |
|---|---|---|---|
| One-time | 92,507 | R$12.83M | 94.38% |
| Repeat | 2,913 | R$0.76M | 5.62% |

Only ~3% of customers are repeat buyers, and they generate just 5.6% of total revenue. **94% of revenue relies on one-time purchases** — this points to a clear business opportunity in post-purchase retention (loyalty programs, remarketing, email campaigns) that's currently untapped.

### 5. Payment behavior
Credit card is the dominant payment method (76,795 uses, avg. 3.5 installments), while boleto (a common Brazilian payment method) is used in single installments only (19,784 uses) — reflecting local payment norms.

### 6. Revenue growth over time
Monthly revenue grew consistently from late 2016 through mid-2018, peaking around April–May 2018 (~R$996K/month). *(Note: the final month in the dataset, Sept 2018, is a partial/incomplete month and should not be read as a real decline.)*

### 7. Seller performance
Top 5 sellers by revenue range from R$187K–229K — a relatively healthy spread rather than dependence on a single dominant seller.

## Query Optimization Case Study

Tested query performance on a `customer_state` filter before and after indexing:

**Before index:**
```
SCAN customers
```

**After index:**
```sql
CREATE INDEX idx_customer_state ON customers(customer_state);
```
```
SEARCH customers USING INDEX idx_customer_state (customer_state=?)
```

Adding the index changed the query plan from a full table scan to an indexed search — demonstrating the performance impact of proper indexing on filtered queries.

## SQL Techniques Used
- Aggregation & filtering (`COUNT`, `SUM`, `AVG`, `GROUP BY`, `HAVING`)
- Multi-table joins across up to 4 tables
- Window functions (`RANK() OVER`, `SUM() OVER`, `LAG()`)
- CTEs (`WITH`) for multi-step logic (customer segmentation, delay bucketing)
- Query optimization via indexing, verified with `EXPLAIN QUERY PLAN`

## Business Recommendations
1. **Invest in delivery reliability** — even minor delays significantly hurt review scores; SLA improvements could directly lift satisfaction.
2. **Build a retention strategy** — repeat customers are a tiny, underleveraged segment; loyalty programs or targeted remarketing could shift revenue away from one-time-purchase dependency.
3. **Regional expansion focus** — revenue is concentrated in SP/Southeast; investigate whether underperforming regions face logistics, pricing, or awareness barriers.

## Repository Structure
```
sql-ecommerce-analysis/
├── README.md
├── queries/
│   ├── 01_basic.sql
│   ├── 02_joins.sql
│   ├── 03_window_functions.sql
│   ├── 04_ctes.sql
│   └── 05_optimization.sql
└── screenshots/
    ├── delivery_delay_vs_reviews.png
    ├── repeat_vs_onetime_customers.png
    ├── monthly_revenue_trend.png
    └── query_optimization_before_after.png
```

-- ============================================
-- TIER 5: QUERY OPTIMIZATION CASE STUDY
-- E-commerce SQL Analysis (Olist Dataset)
-- ============================================

-- Step 1: Check plan for a query filtering on customer_state (before index)
EXPLAIN QUERY PLAN
SELECT * FROM customers WHERE customer_state = 'SP';
-- Result: SCAN customers  (full table scan)

-- Step 2: Add an index
CREATE INDEX idx_customer_state ON customers(customer_state);

-- Step 3: Re-run the same EXPLAIN QUERY PLAN and compare
EXPLAIN QUERY PLAN
SELECT * FROM customers WHERE customer_state = 'SP';
-- Result: SEARCH customers USING INDEX idx_customer_state (customer_state=?)
-- Conclusion: index changed the query plan from a full table scan to a direct
-- indexed search, improving performance on filtered lookups.

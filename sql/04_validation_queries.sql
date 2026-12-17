-- ============================================================================
-- 04_validation_queries.sql
-- Targeted Validation Queries for Olist E-Commerce Data Architecture
-- Validates row counts, primary key uniqueness, foreign key integrity,
-- grain aggregation consistency, and financial reconciliations.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- TEST 1: Staging Table Row Counts vs Raw CSV Audit
-- ----------------------------------------------------------------------------
SELECT 'TEST 1: Table Row Counts' AS test_name;
SELECT 'raw_orders' AS table_name, COUNT(*) AS actual_rows, 99441 AS expected_rows, (COUNT(*) = 99441) AS status FROM raw_orders
UNION ALL
SELECT 'raw_customers', COUNT(*), 99441, (COUNT(*) = 99441) FROM raw_customers
UNION ALL
SELECT 'raw_order_items', COUNT(*), 112650, (COUNT(*) = 112650) FROM raw_order_items
UNION ALL
SELECT 'raw_order_payments', COUNT(*), 103886, (COUNT(*) = 103886) FROM raw_order_payments
UNION ALL
SELECT 'raw_order_reviews', COUNT(*), 99224, (COUNT(*) = 99224) FROM raw_order_reviews
UNION ALL
SELECT 'raw_products', COUNT(*), 32951, (COUNT(*) = 32951) FROM raw_products
UNION ALL
SELECT 'raw_sellers', COUNT(*), 3095, (COUNT(*) = 3095) FROM raw_sellers
UNION ALL
SELECT 'raw_geolocation', COUNT(*), 1000163, (COUNT(*) = 1000163) FROM raw_geolocation
UNION ALL
SELECT 'dim_geolocation_zip', COUNT(*), 19015, (COUNT(*) = 19015) FROM dim_geolocation_zip
UNION ALL
SELECT 'raw_category_translation', COUNT(*), 71, (COUNT(*) = 71) FROM raw_category_translation;

-- ----------------------------------------------------------------------------
-- TEST 2: Primary Key & Grain Uniqueness (Duplicate Count must be 0)
-- ----------------------------------------------------------------------------
SELECT 'TEST 2: Primary Key Uniqueness' AS test_name;
SELECT 'raw_orders.order_id' AS entity, COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_count FROM raw_orders
UNION ALL
SELECT 'raw_customers.customer_id', COUNT(*) - COUNT(DISTINCT customer_id) FROM raw_customers
UNION ALL
SELECT 'raw_products.product_id', COUNT(*) - COUNT(DISTINCT product_id) FROM raw_products
UNION ALL
SELECT 'raw_sellers.seller_id', COUNT(*) - COUNT(DISTINCT seller_id) FROM raw_sellers
UNION ALL
SELECT 'dim_geolocation_zip.geolocation_zip_code_prefix', COUNT(*) - COUNT(DISTINCT geolocation_zip_code_prefix) FROM dim_geolocation_zip
UNION ALL
SELECT 'raw_order_items composite (order_id, order_item_id)', COUNT(*) - COUNT(DISTINCT order_id || '_' || order_item_id) FROM raw_order_items
UNION ALL
SELECT 'raw_order_payments composite (order_id, payment_sequential)', COUNT(*) - COUNT(DISTINCT order_id || '_' || payment_sequential) FROM raw_order_payments
UNION ALL
SELECT 'fct_orders_summary.order_id', COUNT(*) - COUNT(DISTINCT order_id) FROM fct_orders_summary;

-- ----------------------------------------------------------------------------
-- TEST 3: Referential Integrity & Orphan Records
-- ----------------------------------------------------------------------------
SELECT 'TEST 3: Foreign Key Integrity' AS test_name;
SELECT 'orders without customer' AS check_name, COUNT(*) AS orphan_count 
FROM raw_orders o LEFT JOIN raw_customers c ON o.customer_id = c.customer_id WHERE c.customer_id IS NULL
UNION ALL
SELECT 'order_items without valid order', COUNT(*) 
FROM raw_order_items i LEFT JOIN raw_orders o ON i.order_id = o.order_id WHERE o.order_id IS NULL
UNION ALL
SELECT 'order_items without valid product', COUNT(*) 
FROM raw_order_items i LEFT JOIN raw_products p ON i.product_id = p.product_id WHERE p.product_id IS NULL
UNION ALL
SELECT 'order_items without valid seller', COUNT(*) 
FROM raw_order_items i LEFT JOIN raw_sellers s ON i.seller_id = s.seller_id WHERE s.seller_id IS NULL
UNION ALL
SELECT 'order_payments without valid order', COUNT(*) 
FROM raw_order_payments p LEFT JOIN raw_orders o ON p.order_id = o.order_id WHERE o.order_id IS NULL
UNION ALL
SELECT 'order_reviews without valid order', COUNT(*) 
FROM raw_order_reviews r LEFT JOIN raw_orders o ON r.order_id = o.order_id WHERE o.order_id IS NULL;

-- ----------------------------------------------------------------------------
-- TEST 4: Aggregation Grain & Anti-Fan-Out Check
-- ----------------------------------------------------------------------------
SELECT 'TEST 4: Analytical Fact Views Grain' AS test_name;
SELECT 
    'fct_orders_summary' AS view_name,
    COUNT(*) AS total_rows,
    99441 AS expected_rows,
    (COUNT(*) = 99441) AS exact_grain_match
FROM fct_orders_summary
UNION ALL
SELECT 
    'fct_order_items_detail',
    COUNT(*),
    112650,
    (COUNT(*) = 112650)
FROM fct_order_items_detail
UNION ALL
SELECT
    'agg_order_reviews',
    COUNT(*),
    98673,
    (COUNT(*) = 98673)
FROM agg_order_reviews;

-- ----------------------------------------------------------------------------
-- TEST 5: Financial Reconciliation (Source Raw vs Fact View)
-- ----------------------------------------------------------------------------
SELECT 'TEST 5: Financial Reconciliation' AS test_name;
WITH raw_items AS (
    SELECT 
        ROUND(SUM(price), 2) AS raw_item_price_gmv,
        ROUND(SUM(freight_value), 2) AS raw_freight_value
    FROM raw_order_items
),
raw_payments AS (
    SELECT 
        ROUND(SUM(payment_value), 2) AS raw_payment_value
    FROM raw_order_payments
),
fact_totals AS MATERIALIZED (
    SELECT 
        ROUND(SUM(item_price_gmv), 2) AS fact_item_price_gmv,
        ROUND(SUM(total_freight_value), 2) AS fact_freight_value,
        ROUND(SUM(total_payment_value), 2) AS fact_payment_value
    FROM fct_orders_summary
)
SELECT 
    'Item Price GMV' AS metric,
    r.raw_item_price_gmv AS source_raw_sum,
    f.fact_item_price_gmv AS fact_view_sum,
    ROUND(f.fact_item_price_gmv - r.raw_item_price_gmv, 2) AS discrepancy
FROM raw_items r
CROSS JOIN fact_totals f
UNION ALL
SELECT 
    'Freight Value',
    r.raw_freight_value,
    f.fact_freight_value,
    ROUND(f.fact_freight_value - r.raw_freight_value, 2)
FROM raw_items r
CROSS JOIN fact_totals f
UNION ALL
SELECT 
    'Payment Value',
    p.raw_payment_value,
    f.fact_payment_value,
    ROUND(f.fact_payment_value - p.raw_payment_value, 2)
FROM raw_payments p
CROSS JOIN fact_totals f;

-- ----------------------------------------------------------------------------
-- TEST 6: Category Translation & Unclassified Coverage Check
-- ----------------------------------------------------------------------------
SELECT 'TEST 6: Category Translation Coverage' AS test_name;
SELECT 
    translation_status,
    COUNT(*) AS product_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM dim_products), 2) AS pct_of_products
FROM dim_products
GROUP BY translation_status;

-- Verify 0 products have NULL english category
SELECT 
    'products with NULL english category' AS check_name,
    COUNT(*) AS null_english_category_count,
    (COUNT(*) = 0) AS passed
FROM dim_products
WHERE product_category_name_english IS NULL;

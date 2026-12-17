-- ============================================================================
-- 03_aggregated_marts.sql
-- Grain Aggregations and Analytical Fact Views
-- Prevents Cartesian duplication by pre-aggregating each one-to-many relationship
-- to the order grain (1:1 with order_id) before joining.
-- Distinguishes clearly between item price GMV, freight charges, and payment totals.
-- ============================================================================

-- 1. Aggregated Order Items (Grain: 1 row per order_id)
DROP VIEW IF EXISTS agg_order_items;
CREATE VIEW agg_order_items AS
SELECT
    order_id,
    COUNT(order_item_id) AS items_count,
    COUNT(DISTINCT product_id) AS unique_products_count,
    COUNT(DISTINCT seller_id) AS unique_sellers_count,
    ROUND(SUM(price), 2) AS total_item_price_gmv,
    ROUND(SUM(freight_value), 2) AS total_freight_value,
    ROUND(SUM(price + freight_value), 2) AS order_items_subtotal,
    MAX(shipping_limit_date) AS max_shipping_limit_date
FROM raw_order_items
GROUP BY order_id;

-- 2. Aggregated Order Payments (Grain: 1 row per order_id)
DROP VIEW IF EXISTS agg_order_payments;
CREATE VIEW agg_order_payments AS
SELECT
    order_id,
    COUNT(payment_sequential) AS payments_count,
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    MAX(payment_installments) AS max_installments,
    MAX(CASE WHEN payment_type = 'credit_card' THEN 1 ELSE 0 END) AS used_credit_card,
    MAX(CASE WHEN payment_type = 'boleto' THEN 1 ELSE 0 END) AS used_boleto,
    MAX(CASE WHEN payment_type = 'voucher' THEN 1 ELSE 0 END) AS used_voucher,
    MAX(CASE WHEN payment_type = 'debit_card' THEN 1 ELSE 0 END) AS used_debit_card,
    GROUP_CONCAT(DISTINCT payment_type) AS payment_types_list
FROM raw_order_payments
GROUP BY order_id;

-- 3. Aggregated Order Reviews (Grain: 1 row per order_id)
-- Calculates average review score and latest review score separately,
-- applying a deterministic ranking rule for tie-breaking:
-- review_answer_timestamp DESC, review_creation_date DESC, review_id DESC
DROP VIEW IF EXISTS agg_order_reviews;
CREATE VIEW agg_order_reviews AS
WITH ranked_reviews AS (
    SELECT
        order_id,
        review_id,
        review_score,
        review_comment_title,
        review_comment_message,
        review_creation_date,
        review_answer_timestamp,
        ROW_NUMBER() OVER (
            PARTITION BY order_id 
            ORDER BY 
                review_answer_timestamp DESC, 
                review_creation_date DESC, 
                review_id DESC
        ) AS review_rank
    FROM raw_order_reviews
),
latest_reviews AS (
    SELECT
        order_id,
        review_id AS latest_review_id,
        review_score AS latest_review_score,
        review_comment_title AS latest_review_comment_title,
        review_comment_message AS latest_review_comment_message,
        review_creation_date AS latest_review_creation_date,
        review_answer_timestamp AS latest_review_answer_timestamp
    FROM ranked_reviews
    WHERE review_rank = 1
),
review_aggregates AS (
    SELECT
        order_id,
        COUNT(*) AS total_reviews_count,
        ROUND(AVG(review_score), 2) AS avg_review_score,
        MIN(review_score) AS min_review_score,
        MAX(review_score) AS max_review_score,
        SUM(CASE WHEN review_comment_message IS NOT NULL AND TRIM(review_comment_message) != '' THEN 1 ELSE 0 END) AS reviews_with_message_count
    FROM raw_order_reviews
    GROUP BY order_id
)
SELECT
    a.order_id,
    a.total_reviews_count,
    a.avg_review_score,
    a.min_review_score,
    a.max_review_score,
    a.reviews_with_message_count,
    l.latest_review_id,
    l.latest_review_score,
    l.latest_review_comment_title,
    l.latest_review_comment_message,
    l.latest_review_creation_date,
    l.latest_review_answer_timestamp
FROM review_aggregates a
JOIN latest_reviews l
    ON a.order_id = l.order_id;

-- 4. Unified Orders Summary Fact View (Grain: 1 row per order_id, exactly 99,441 rows)
DROP VIEW IF EXISTS fct_orders_summary;
CREATE VIEW fct_orders_summary AS
SELECT
    -- Order Identifiers
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    o.order_status,
    
    -- Timestamps
    o.order_purchase_timestamp,
    o.order_approved_at,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    
    -- Date Attributes for Cohort and Trend Analysis
    SUBSTR(o.order_purchase_timestamp, 1, 4) AS purchase_year,
    SUBSTR(o.order_purchase_timestamp, 1, 7) AS purchase_year_month,
    SUBSTR(o.order_purchase_timestamp, 1, 10) AS purchase_date,
    
    -- Delivery Performance & SLA Metrics (in days)
    CASE 
        WHEN o.order_delivered_customer_date IS NOT NULL 
        THEN ROUND(JULIANDAY(o.order_delivered_customer_date) - JULIANDAY(o.order_purchase_timestamp), 2)
        ELSE NULL 
    END AS delivery_actual_duration_days,
    
    ROUND(JULIANDAY(o.order_estimated_delivery_date) - JULIANDAY(o.order_purchase_timestamp), 2) AS delivery_estimated_duration_days,
    
    CASE 
        WHEN o.order_delivered_customer_date IS NOT NULL 
        THEN ROUND(JULIANDAY(o.order_delivered_customer_date) - JULIANDAY(o.order_estimated_delivery_date), 2)
        ELSE NULL 
    END AS delivery_delay_vs_estimate_days,
    
    CASE 
        WHEN o.order_delivered_customer_date IS NOT NULL 
        THEN CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END
        ELSE NULL 
    END AS is_delayed,
    
    -- Customer Location
    c.customer_city,
    c.customer_state,
    c.customer_zip_code_prefix,
    c.customer_latitude,
    c.customer_longitude,
    
    -- Order Items Metrics (Guaranteed no double-counting)
    COALESCE(i.items_count, 0) AS items_count,
    COALESCE(i.unique_products_count, 0) AS unique_products_count,
    COALESCE(i.unique_sellers_count, 0) AS unique_sellers_count,
    COALESCE(i.total_item_price_gmv, 0.0) AS item_price_gmv,
    COALESCE(i.total_freight_value, 0.0) AS total_freight_value,
    COALESCE(i.order_items_subtotal, 0.0) AS order_items_subtotal,
    
    -- Payments Metrics (Guaranteed no double-counting)
    COALESCE(p.payments_count, 0) AS payments_count,
    COALESCE(p.total_payment_value, 0.0) AS total_payment_value,
    p.max_installments,
    p.payment_types_list,
    
    -- Reconciliation Difference: Payments - (Item Price + Freight)
    ROUND(COALESCE(p.total_payment_value, 0.0) - COALESCE(i.order_items_subtotal, 0.0), 2) AS payment_vs_items_variance,
    
    -- Reviews Metrics (Separate average and latest score)
    r.total_reviews_count,
    r.avg_review_score,
    r.latest_review_score,
    r.latest_review_comment_message,
    r.latest_review_answer_timestamp

FROM raw_orders o
LEFT JOIN dim_customers c
    ON o.customer_id = c.customer_id
LEFT JOIN agg_order_items i
    ON o.order_id = i.order_id
LEFT JOIN agg_order_payments p
    ON o.order_id = p.order_id
LEFT JOIN agg_order_reviews r
    ON o.order_id = r.order_id;

-- 5. Order Items Detail Fact View (Grain: 1 row per order item, exactly 112,650 rows)
DROP VIEW IF EXISTS fct_order_items_detail;
CREATE VIEW fct_order_items_detail AS
SELECT
    i.order_id,
    i.order_item_id,
    i.product_id,
    i.seller_id,
    o.customer_id,
    c.customer_unique_id,
    o.order_status,
    o.order_purchase_timestamp,
    SUBSTR(o.order_purchase_timestamp, 1, 7) AS purchase_year_month,
    i.shipping_limit_date,
    i.price AS item_price,
    i.freight_value AS item_freight,
    ROUND(i.price + i.freight_value, 2) AS item_total_cost,
    
    -- Product Attributes
    p.raw_category_name,
    p.product_category_name_english,
    p.translation_status,
    p.product_weight_g,
    p.product_volume_cm3,
    
    -- Seller Attributes
    s.seller_city,
    s.seller_state,
    s.seller_zip_code_prefix,
    
    -- Customer Attributes
    c.customer_city,
    c.customer_state,
    c.customer_zip_code_prefix,
    
    -- Cross-State Logistics Flag
    CASE WHEN s.seller_state = c.customer_state THEN 1 ELSE 0 END AS is_interstate_delivery
FROM raw_order_items i
JOIN raw_orders o
    ON i.order_id = o.order_id
LEFT JOIN dim_products p
    ON i.product_id = p.product_id
LEFT JOIN dim_sellers s
    ON i.seller_id = s.seller_id
LEFT JOIN dim_customers c
    ON o.customer_id = c.customer_id;

-- ============================================================================
-- 05_business_queries.sql
-- High-Impact Business and Portfolio Analytics Queries
-- Answers core e-commerce questions on revenue, delivery SLAs, customer RFM,
-- seller concentration, and payment behavior.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Monthly Executive Performance: GMV, Order Volume, AOV, and MoM Trends
-- ----------------------------------------------------------------------------
WITH monthly_metrics AS (
    SELECT
        purchase_year_month,
        COUNT(order_id) AS total_orders,
        COUNT(CASE WHEN order_status = 'delivered' THEN 1 END) AS delivered_orders,
        ROUND(SUM(item_price_gmv), 2) AS monthly_gmv,
        ROUND(SUM(total_freight_value), 2) AS monthly_freight,
        ROUND(SUM(item_price_gmv + total_freight_value), 2) AS monthly_total_sales,
        ROUND(AVG(item_price_gmv), 2) AS average_order_value
    FROM fct_orders_summary
    -- Filter to active operating period (excluding edge launch/tail months)
    WHERE purchase_year_month BETWEEN '2017-01' AND '2018-08'
    GROUP BY purchase_year_month
)
SELECT
    purchase_year_month,
    total_orders,
    delivered_orders,
    monthly_gmv,
    monthly_freight,
    average_order_value,
    ROUND(((monthly_gmv - LAG(monthly_gmv) OVER (ORDER BY purchase_year_month)) / 
           LAG(monthly_gmv) OVER (ORDER BY purchase_year_month)) * 100.0, 2) AS gmv_mom_growth_pct
FROM monthly_metrics
ORDER BY purchase_year_month;

-- ----------------------------------------------------------------------------
-- 2. Delivery SLA Performance & Impact on Customer Review Rating
-- ----------------------------------------------------------------------------
SELECT
    CASE 
        WHEN is_delayed = 1 THEN 'Delayed Delivery'
        WHEN is_delayed = 0 THEN 'On-Time / Early'
        ELSE 'Undelivered / Unknown'
    END AS delivery_status_group,
    COUNT(*) AS total_orders,
    ROUND(AVG(delivery_actual_duration_days), 1) AS avg_delivery_days,
    ROUND(AVG(delivery_delay_vs_estimate_days), 1) AS avg_delay_days,
    ROUND(AVG(latest_review_score), 2) AS avg_customer_rating,
    ROUND(COUNT(CASE WHEN latest_review_score = 1 THEN 1 END) * 100.0 / COUNT(*), 2) AS pct_1_star_reviews,
    ROUND(COUNT(CASE WHEN latest_review_score = 5 THEN 1 END) * 100.0 / COUNT(*), 2) AS pct_5_star_reviews
FROM fct_orders_summary
WHERE order_status = 'delivered'
GROUP BY 1
ORDER BY avg_customer_rating DESC;

-- ----------------------------------------------------------------------------
-- 3. Customer RFM Segmentation (Recency, Frequency, Monetary Value)
-- ----------------------------------------------------------------------------
WITH customer_rfm_base AS (
    SELECT
        customer_unique_id,
        -- Reference date: 1 day after dataset maximum purchase date (2018-10-18)
        ROUND(JULIANDAY('2018-10-18') - JULIANDAY(MAX(order_purchase_timestamp)), 0) AS recency_days,
        COUNT(DISTINCT order_id) AS frequency_orders,
        ROUND(SUM(item_price_gmv), 2) AS monetary_gmv
    FROM fct_orders_summary
    WHERE order_status NOT IN ('canceled', 'unavailable')
    GROUP BY customer_unique_id
),
rfm_scored AS (
    SELECT
        customer_unique_id,
        recency_days,
        frequency_orders,
        monetary_gmv,
        NTILE(4) OVER (ORDER BY recency_days DESC) AS r_score,     -- Lower recency days = higher score
        NTILE(4) OVER (ORDER BY monetary_gmv ASC) AS m_score       -- Higher spend = higher score
    FROM customer_rfm_base
)
SELECT
    CASE
        WHEN frequency_orders > 1 AND r_score >= 3 AND m_score >= 3 THEN 'Champions (High Spend Repeaters)'
        WHEN frequency_orders > 1 THEN 'Loyal Repeat Buyers'
        WHEN r_score = 4 AND m_score >= 3 THEN 'Recent High-Value Spenders'
        WHEN r_score >= 3 THEN 'Promising Recent Buyers'
        WHEN r_score <= 2 AND m_score >= 3 THEN 'At-Risk High-Value Customers'
        ELSE 'Standard One-Time / Hibernating'
    END AS customer_segment,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM rfm_scored), 2) AS pct_customers,
    ROUND(AVG(recency_days), 1) AS avg_recency_days,
    ROUND(AVG(frequency_orders), 2) AS avg_orders_per_customer,
    ROUND(AVG(monetary_gmv), 2) AS avg_monetary_spend,
    ROUND(SUM(monetary_gmv), 2) AS total_segment_gmv
FROM rfm_scored
GROUP BY 1
ORDER BY total_segment_gmv DESC;

-- ----------------------------------------------------------------------------
-- 4. Top 10 Product Categories by Revenue and Performance
-- ----------------------------------------------------------------------------
SELECT
    product_category_name_english AS category,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(order_item_id) AS total_items_sold,
    ROUND(SUM(item_price), 2) AS category_gmv,
    ROUND(SUM(item_freight), 2) AS total_freight,
    ROUND(AVG(item_price), 2) AS avg_item_price,
    ROUND(SUM(item_price) * 100.0 / (SELECT SUM(item_price) FROM fct_order_items_detail), 2) AS pct_total_gmv
FROM fct_order_items_detail
GROUP BY product_category_name_english
ORDER BY category_gmv DESC
LIMIT 10;

-- ----------------------------------------------------------------------------
-- 5. Seller Concentration & Pareto 80/20 Rule Analysis
-- ----------------------------------------------------------------------------
WITH seller_revenues AS (
    SELECT
        seller_id,
        seller_state,
        COUNT(DISTINCT order_id) AS orders_fulfilled,
        ROUND(SUM(item_price), 2) AS seller_gmv,
        ROW_NUMBER() OVER (ORDER BY SUM(item_price) DESC) AS revenue_rank,
        COUNT(*) OVER () AS total_sellers,
        SUM(SUM(item_price)) OVER () AS total_network_gmv
    FROM fct_order_items_detail
    GROUP BY seller_id, seller_state
),
cumulative_sellers AS (
    SELECT
        seller_id,
        seller_state,
        orders_fulfilled,
        seller_gmv,
        revenue_rank,
        ROUND((revenue_rank * 100.0 / total_sellers), 2) AS percentile_sellers,
        ROUND(SUM(seller_gmv) OVER (ORDER BY revenue_rank) * 100.0 / total_network_gmv, 2) AS cumulative_gmv_pct
    FROM seller_revenues
)
SELECT
    CASE
        WHEN percentile_sellers <= 5 THEN 'Top 5% Sellers'
        WHEN percentile_sellers <= 20 THEN 'Top 5-20% Sellers'
        WHEN percentile_sellers <= 50 THEN 'Middle 20-50% Sellers'
        ELSE 'Bottom 50% Long-Tail Sellers'
    END AS seller_tier,
    COUNT(*) AS seller_count,
    ROUND(SUM(seller_gmv), 2) AS tier_gmv,
    ROUND(SUM(seller_gmv) * 100.0 / (SELECT total_network_gmv FROM seller_revenues LIMIT 1), 2) AS pct_of_network_gmv
FROM cumulative_sellers
GROUP BY 1
ORDER BY tier_gmv DESC;

-- ----------------------------------------------------------------------------
-- 6. Consumer Payment Behavior: Methods & Installment Preferences
-- ----------------------------------------------------------------------------
SELECT
    payment_type,
    COUNT(DISTINCT order_id) AS order_count,
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    ROUND(AVG(payment_value), 2) AS avg_transaction_value,
    ROUND(AVG(payment_installments), 1) AS avg_installments,
    MAX(payment_installments) AS max_installments,
    ROUND(SUM(payment_value) * 100.0 / (SELECT SUM(payment_value) FROM raw_order_payments), 2) AS pct_of_total_payments
FROM raw_order_payments
GROUP BY payment_type
ORDER BY total_payment_value DESC;

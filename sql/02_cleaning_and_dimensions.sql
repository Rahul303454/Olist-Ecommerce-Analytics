-- ============================================================================
-- 02_cleaning_and_dimensions.sql
-- Cleaned Dimension Views and Lookup Structures
-- Geolocation is deduplicated to 1 row per zip code prefix to eliminate Cartesian joins.
-- Missing and untranslated product categories are preserved transparently.
-- ============================================================================

-- 1. Deduplicated Geolocation Dimension (1 row per zip_code_prefix)
DROP VIEW IF EXISTS dim_geolocation_zip;
CREATE VIEW dim_geolocation_zip AS
SELECT
    geolocation_zip_code_prefix,
    ROUND(AVG(geolocation_lat), 6) AS avg_latitude,
    ROUND(AVG(geolocation_lng), 6) AS avg_longitude,
    -- Representative city and state (max chosen deterministically)
    MAX(geolocation_city) AS representative_city,
    MAX(geolocation_state) AS representative_state,
    COUNT(*) AS raw_coordinate_points_count
FROM raw_geolocation
GROUP BY geolocation_zip_code_prefix;

-- 2. Products Dimension with Complete Category Translation Fallback
DROP VIEW IF EXISTS dim_products;
CREATE VIEW dim_products AS
SELECT
    p.product_id,
    p.product_category_name AS raw_category_name,
    CASE
        WHEN t.product_category_name_english IS NOT NULL THEN t.product_category_name_english
        WHEN p.product_category_name = 'pc_gamer' THEN 'pc_gamer'
        WHEN p.product_category_name = 'portateis_cozinha_e_preparadores_de_alimentos' THEN 'portable_kitchen_food_preparers'
        WHEN p.product_category_name IS NULL THEN 'unclassified'
        ELSE p.product_category_name
    END AS product_category_name_english,
    CASE
        WHEN t.product_category_name_english IS NOT NULL THEN 'official_translation'
        WHEN p.product_category_name IN ('pc_gamer', 'portateis_cozinha_e_preparadores_de_alimentos') THEN 'custom_mapped'
        WHEN p.product_category_name IS NULL THEN 'missing_in_source'
        ELSE 'untranslated'
    END AS translation_status,
    p.product_name_lenght AS product_name_length,
    p.product_description_lenght AS product_description_length,
    p.product_photos_qty,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm,
    ROUND(p.product_length_cm * p.product_height_cm * p.product_width_cm, 2) AS product_volume_cm3
FROM raw_products p
LEFT JOIN raw_category_translation t
    ON p.product_category_name = t.product_category_name;

-- 3. Customers Dimension (Customer Token to Unique Customer Entity)
DROP VIEW IF EXISTS dim_customers;
CREATE VIEW dim_customers AS
SELECT
    c.customer_id,
    c.customer_unique_id,
    c.customer_zip_code_prefix,
    c.customer_city,
    c.customer_state,
    g.avg_latitude AS customer_latitude,
    g.avg_longitude AS customer_longitude
FROM raw_customers c
LEFT JOIN dim_geolocation_zip g
    ON c.customer_zip_code_prefix = g.geolocation_zip_code_prefix;

-- 4. Unique Customers Entity Dimension (Aggregated at true individual grain)
DROP VIEW IF EXISTS dim_unique_customers;
CREATE VIEW dim_unique_customers AS
SELECT
    customer_unique_id,
    COUNT(DISTINCT customer_id) AS total_orders_placed,
    MAX(customer_state) AS primary_state,
    MAX(customer_city) AS primary_city,
    MAX(customer_zip_code_prefix) AS primary_zip_code_prefix
FROM raw_customers
GROUP BY customer_unique_id;

-- 5. Sellers Dimension with Geolocation
DROP VIEW IF EXISTS dim_sellers;
CREATE VIEW dim_sellers AS
SELECT
    s.seller_id,
    s.seller_zip_code_prefix,
    s.seller_city,
    s.seller_state,
    g.avg_latitude AS seller_latitude,
    g.avg_longitude AS seller_longitude
FROM raw_sellers s
LEFT JOIN dim_geolocation_zip g
    ON s.seller_zip_code_prefix = g.geolocation_zip_code_prefix;

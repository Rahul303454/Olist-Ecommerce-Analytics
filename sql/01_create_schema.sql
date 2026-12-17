-- ============================================================================
-- 01_create_schema.sql
-- Raw Staging Tables and Primary Index Structures for Olist E-Commerce Dataset
-- All raw tables faithfully reflect the original CSV schemas without alterations.
-- ============================================================================

-- 1. Orders Staging Table
DROP TABLE IF EXISTS raw_orders;
CREATE TABLE raw_orders (
    order_id                        TEXT PRIMARY KEY,
    customer_id                     TEXT NOT NULL,
    order_status                    TEXT NOT NULL,
    order_purchase_timestamp        TEXT NOT NULL,
    order_approved_at               TEXT,
    order_delivered_carrier_date    TEXT,
    order_delivered_customer_date   TEXT,
    order_estimated_delivery_date   TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON raw_orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_purchase_ts ON raw_orders(order_purchase_timestamp);
CREATE INDEX IF NOT EXISTS idx_orders_status ON raw_orders(order_status);

-- 2. Customers Staging Table
DROP TABLE IF EXISTS raw_customers;
CREATE TABLE raw_customers (
    customer_id                 TEXT PRIMARY KEY,
    customer_unique_id          TEXT NOT NULL,
    customer_zip_code_prefix    INTEGER NOT NULL,
    customer_city               TEXT NOT NULL,
    customer_state              TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_customers_unique_id ON raw_customers(customer_unique_id);
CREATE INDEX IF NOT EXISTS idx_customers_zip ON raw_customers(customer_zip_code_prefix);

-- 3. Order Items Staging Table
DROP TABLE IF EXISTS raw_order_items;
CREATE TABLE raw_order_items (
    order_id                TEXT NOT NULL,
    order_item_id           INTEGER NOT NULL,
    product_id              TEXT NOT NULL,
    seller_id               TEXT NOT NULL,
    shipping_limit_date     TEXT NOT NULL,
    price                   REAL NOT NULL,
    freight_value           REAL NOT NULL,
    PRIMARY KEY (order_id, order_item_id)
);

CREATE INDEX IF NOT EXISTS idx_order_items_product_id ON raw_order_items(product_id);
CREATE INDEX IF NOT EXISTS idx_order_items_seller_id ON raw_order_items(seller_id);
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON raw_order_items(order_id);

-- 4. Order Payments Staging Table
DROP TABLE IF EXISTS raw_order_payments;
CREATE TABLE raw_order_payments (
    order_id                TEXT NOT NULL,
    payment_sequential      INTEGER NOT NULL,
    payment_type            TEXT NOT NULL,
    payment_installments    INTEGER NOT NULL,
    payment_value           REAL NOT NULL,
    PRIMARY KEY (order_id, payment_sequential)
);

CREATE INDEX IF NOT EXISTS idx_order_payments_order_id ON raw_order_payments(order_id);
CREATE INDEX IF NOT EXISTS idx_order_payments_type ON raw_order_payments(payment_type);

-- 5. Order Reviews Staging Table
DROP TABLE IF EXISTS raw_order_reviews;
CREATE TABLE raw_order_reviews (
    review_id                   TEXT NOT NULL,
    order_id                    TEXT NOT NULL,
    review_score                INTEGER NOT NULL,
    review_comment_title        TEXT,
    review_comment_message      TEXT,
    review_creation_date        TEXT NOT NULL,
    review_answer_timestamp     TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_order_reviews_order_id ON raw_order_reviews(order_id);
CREATE INDEX IF NOT EXISTS idx_order_reviews_review_id ON raw_order_reviews(review_id);
CREATE INDEX IF NOT EXISTS idx_order_reviews_score ON raw_order_reviews(review_score);

-- 6. Products Staging Table
DROP TABLE IF EXISTS raw_products;
CREATE TABLE raw_products (
    product_id                  TEXT PRIMARY KEY,
    product_category_name       TEXT,
    product_name_lenght         REAL,
    product_description_lenght  REAL,
    product_photos_qty          REAL,
    product_weight_g            REAL,
    product_length_cm           REAL,
    product_height_cm           REAL,
    product_width_cm            REAL
);

CREATE INDEX IF NOT EXISTS idx_products_category ON raw_products(product_category_name);

-- 7. Product Category Translation Staging Table
DROP TABLE IF EXISTS raw_category_translation;
CREATE TABLE raw_category_translation (
    product_category_name           TEXT PRIMARY KEY,
    product_category_name_english   TEXT NOT NULL
);

-- 8. Sellers Staging Table
DROP TABLE IF EXISTS raw_sellers;
CREATE TABLE raw_sellers (
    seller_id                   TEXT PRIMARY KEY,
    seller_zip_code_prefix      INTEGER NOT NULL,
    seller_city                 TEXT NOT NULL,
    seller_state                TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_sellers_zip ON raw_sellers(seller_zip_code_prefix);

-- 9. Geolocation Staging Table
DROP TABLE IF EXISTS raw_geolocation;
CREATE TABLE raw_geolocation (
    geolocation_zip_code_prefix INTEGER NOT NULL,
    geolocation_lat             REAL NOT NULL,
    geolocation_lng             REAL NOT NULL,
    geolocation_city            TEXT NOT NULL,
    geolocation_state           TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_geo_zip ON raw_geolocation(geolocation_zip_code_prefix);

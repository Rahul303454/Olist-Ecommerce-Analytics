// ==============================================================================
// OLIST BRAZILIAN E-COMMERCE ANALYTICS - POWER QUERY M SCRIPTS
// Curated Analytical Staging Tables (UTF-8, RFC 4180 CSV, Null-Preserving)
// Location: G:\Ecommerce-Sales-analysis\data\processed_pbi\
// ==============================================================================

// ------------------------------------------------------------------------------
// 1. fct_orders_summary (Order Grain Fact Table - 99,441 rows, 37 columns)
// ------------------------------------------------------------------------------
let
    Source = Csv.Document(
        File.Contents("G:\Ecommerce-Sales-analysis\data\processed_pbi\fct_orders_summary.csv"),
        [Delimiter=",", Columns=37, Encoding=65001, QuoteStyle=QuoteStyle.Csv]
    ),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"order_id", type text},
        {"customer_id", type text},
        {"customer_unique_id", type text},
        {"order_status", type text},
        {"order_purchase_timestamp", type datetime},
        {"order_approved_at", type datetime},
        {"order_delivered_carrier_date", type datetime},
        {"order_delivered_customer_date", type datetime},
        {"order_estimated_delivery_date", type datetime},
        {"purchase_year", Int64.Type},
        {"purchase_year_month", type text},
        {"purchase_date", type date},
        {"delivery_actual_duration_days", type number},
        {"delivery_estimated_duration_days", type number},
        {"delivery_delay_vs_estimate_days", type number},
        {"is_delayed", Int64.Type},
        {"customer_city", type text},
        {"customer_state", type text},
        {"customer_zip_code_prefix", type text},
        {"customer_latitude", type number},
        {"customer_longitude", type number},
        {"items_count", Int64.Type},
        {"unique_products_count", Int64.Type},
        {"unique_sellers_count", Int64.Type},
        {"item_price_gmv", type number},
        {"total_freight_value", type number},
        {"order_items_subtotal", type number},
        {"payments_count", Int64.Type},
        {"total_payment_value", type number},
        {"max_installments", Int64.Type},
        {"payment_types_list", type text},
        {"payment_vs_items_variance", type number},
        {"total_reviews_count", Int64.Type},
        {"avg_review_score", type number},
        {"latest_review_score", type number},
        {"latest_review_comment_message", type text},
        {"latest_review_answer_timestamp", type datetime}
    })
in
    #"Changed Type"

// ------------------------------------------------------------------------------
// 2. fct_order_items_detail (Item Grain Fact Table - 112,650 rows, 25 columns)
// ------------------------------------------------------------------------------
let
    Source = Csv.Document(
        File.Contents("G:\Ecommerce-Sales-analysis\data\processed_pbi\fct_order_items_detail.csv"),
        [Delimiter=",", Columns=25, Encoding=65001, QuoteStyle=QuoteStyle.Csv]
    ),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"order_id", type text},
        {"order_item_id", Int64.Type},
        {"product_id", type text},
        {"seller_id", type text},
        {"customer_id", type text},
        {"customer_unique_id", type text},
        {"order_status", type text},
        {"order_purchase_timestamp", type datetime},
        {"purchase_year_month", type text},
        {"shipping_limit_date", type datetime},
        {"item_price", type number},
        {"item_freight", type number},
        {"item_total_cost", type number},
        {"raw_category_name", type text},
        {"product_category_name_english", type text},
        {"translation_status", type text},
        {"product_weight_g", type number},
        {"product_volume_cm3", type number},
        {"seller_city", type text},
        {"seller_state", type text},
        {"seller_zip_code_prefix", type text},
        {"customer_city", type text},
        {"customer_state", type text},
        {"customer_zip_code_prefix", type text},
        {"is_interstate_delivery", Int64.Type}
    })
in
    #"Changed Type"

// ------------------------------------------------------------------------------
// 3. fact_order_payments (Payment Grain Fact Table - 103,886 rows, 5 columns)
// ------------------------------------------------------------------------------
let
    Source = Csv.Document(
        File.Contents("G:\Ecommerce-Sales-analysis\data\processed_pbi\fact_order_payments.csv"),
        [Delimiter=",", Columns=5, Encoding=65001, QuoteStyle=QuoteStyle.Csv]
    ),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"order_id", type text},
        {"payment_sequential", Int64.Type},
        {"payment_type", type text},
        {"payment_installments", Int64.Type},
        {"payment_value", type number}
    })
in
    #"Changed Type"

// ------------------------------------------------------------------------------
// 4. dim_products (Product Dimension Table - 32,951 rows, 12 columns)
// ------------------------------------------------------------------------------
let
    Source = Csv.Document(
        File.Contents("G:\Ecommerce-Sales-analysis\data\processed_pbi\dim_products.csv"),
        [Delimiter=",", Columns=12, Encoding=65001, QuoteStyle=QuoteStyle.Csv]
    ),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"product_id", type text},
        {"raw_category_name", type text},
        {"product_category_name_english", type text},
        {"translation_status", type text},
        {"product_name_length", Int64.Type},
        {"product_description_length", Int64.Type},
        {"product_photos_qty", Int64.Type},
        {"product_weight_g", type number},
        {"product_length_cm", type number},
        {"product_height_cm", type number},
        {"product_width_cm", type number},
        {"product_volume_cm3", type number}
    })
in
    #"Changed Type"

// ------------------------------------------------------------------------------
// 5. dim_sellers (Seller Dimension Table - 3,095 rows, 6 columns)
// ------------------------------------------------------------------------------
let
    Source = Csv.Document(
        File.Contents("G:\Ecommerce-Sales-analysis\data\processed_pbi\dim_sellers.csv"),
        [Delimiter=",", Columns=6, Encoding=65001, QuoteStyle=QuoteStyle.Csv]
    ),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"seller_id", type text},
        {"seller_zip_code_prefix", type text},
        {"seller_city", type text},
        {"seller_state", type text},
        {"seller_latitude", type number},
        {"seller_longitude", type number}
    })
in
    #"Changed Type"

// ------------------------------------------------------------------------------
// 6. dim_customer_rfm (Customer RFM Dimension Table - 96,096 rows, 12 columns)
// ------------------------------------------------------------------------------
let
    Source = Csv.Document(
        File.Contents("G:\Ecommerce-Sales-analysis\data\processed_pbi\dim_customer_rfm.csv"),
        [Delimiter=",", Columns=12, Encoding=65001, QuoteStyle=QuoteStyle.Csv]
    ),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"customer_unique_id", type text},
        {"primary_state", type text},
        {"primary_city", type text},
        {"primary_zip_code_prefix", type text},
        {"recency_days", Int64.Type},
        {"frequency_orders", Int64.Type},
        {"monetary_gmv", type number},
        {"monetary_freight", type number},
        {"is_valid_rfm_customer", Int64.Type},
        {"r_score", Int64.Type},
        {"m_score", Int64.Type},
        {"customer_segment", type text}
    })
in
    #"Changed Type"

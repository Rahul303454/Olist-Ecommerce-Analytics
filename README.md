# E-Commerce Sales & Logistics Analysis (Olist Brazil)

End-to-end analytical data architecture, exploratory data analysis, and executive Power BI dashboard built on the Olist Brazilian E-Commerce dataset (~100,000 real customer orders from 2016 to 2018).

---

## 1. Project Overview & Tech Stack

* **Workspace**: `G:\Ecommerce-Sales-analysis`
* **Python Runtime**: Python 3.14.7 (managed via `uv`, virtual environment in `.venv`)
* **Libraries**: `sqlite3`, `pandas` (>=3.1.0), `numpy` (>=2.5.4), `matplotlib` (>=3.11.2), `seaborn` (>=0.13.2), `jupyter` / `ipykernel`
* **Database**: SQLite 3 (`ecommerce.db`, 194,441,216 bytes)
* **Dataset**: 9 source CSV files located in `datasets/`
* **BI & Visualization**: Microsoft Power BI Desktop `2.156.951.0` (`dashboard/Olist_Ecommerce_Analytics.pbip`, Tabular `model.bim`, Power Query M, DAX, and custom JSON theme)

---

## 2. Safe Instructions for Reopening & Working with the Project

> [!WARNING]
> **CRITICAL DATABASE SAFETY INSTRUCTION**
> **DO NOT RUN `sql/00_init_database.py`**.
> That script contains table-drop (`DROP TABLE IF EXISTS`) and re-ingestion commands designed only for cold-start initial database provisioning. Running it will wipe and re-load all 1,000,000+ records.
>
> `ecommerce.db` is already fully populated, indexed, and verified.

### Safe Interaction Workflow
1. **Connect to the Database**: Always connect using read-only mode to prevent unintended writes or locks:
   * **Python**: `sqlite3.connect("file:ecommerce.db?mode=ro", uri=True)`
   * **CLI**: `sqlite3 -readonly ecommerce.db`
2. **Re-running SQLite Validations**: Execute `sql/04_validation_queries.sql` in any read-only SQLite client to verify all 6 automated data-quality test suites without altering table structures.
3. **Opening & Refreshing Power BI Safely**:
   * Open `dashboard/Olist_Ecommerce_Analytics.pbip` in Power BI Desktop (`File` → `Open report`). It opens on **Page 1 — `1. Executive Overview`**.
   * Power BI refreshes **exclusively** from the 6 pre-exported CSVs in `data/processed_pbi/` (never from `ecommerce.db` or `datasets/` directly).
   * Do **not** reinitialize `ecommerce.db` or overwrite `data/processed_pbi/*.csv` during normal dashboard use.
4. **Database Checkpoint**: A verified byte-for-byte backup is available at `ecommerce.db.bak` (194,441,216 bytes).

---

## 3. Data Architecture & Schema Design (Phase 1)

The data model follows an ELT pattern with raw staging tables, deduplicated dimensions, grain-preserving aggregate CTE views, and unified analytical fact marts.

```
+-----------------------------------------------------------------------------------+
|                              RAW STAGING TABLES (9)                              |
| raw_orders | raw_customers | raw_order_items | raw_order_payments | ... (9 CSVs) |
+-----------------------------------------------------------------------------------+
                                         │
                                         ▼
+-----------------------------------------------------------------------------------+
|                            CLEANED DIMENSIONS (5)                                 |
| dim_geolocation_zip (1:1 zip) │ dim_products │ dim_customers │ dim_sellers │ ...  |
+-----------------------------------------------------------------------------------+
                                         │
                                         ▼
+-----------------------------------------------------------------------------------+
|                        PRE-AGGREGATED GRAIN MARTS (3)                             |
| agg_order_items (1:1 order) │ agg_order_payments (1:1) │ agg_order_reviews (1:1)  |
+-----------------------------------------------------------------------------------+
                                         │
                                         ▼
+-----------------------------------------------------------------------------------+
|                           ANALYTICAL FACT MARTS (2)                               |
| fct_orders_summary (Order Grain: 99,441 rows)                                     |
| fct_order_items_detail (Item Grain: 112,650 rows)                                 |
+-----------------------------------------------------------------------------------+
```

### Raw Staging Tables
All staging tables reflect the original CSV schemas without loss of source fidelity:

| Table Name | Source File | Row Count (Verified) | Grain / Primary Key |
| :--- | :--- | :---: | :--- |
| `raw_orders` | `olist_orders_dataset.csv` | **99,441** | `order_id` (PK) |
| `raw_customers` | `olist_customers_dataset.csv` | **99,441** | `customer_id` (PK) |
| `raw_order_items` | `olist_order_items_dataset.csv` | **112,650** | Composite `(order_id, order_item_id)` |
| `raw_order_payments` | `olist_order_payments_dataset.csv` | **103,886** | Composite `(order_id, payment_sequential)` |
| `raw_order_reviews` | `olist_order_reviews_dataset.csv` | **99,224** | `review_id` (with order association) |
| `raw_products` | `olist_products_dataset.csv` | **32,951** | `product_id` (PK) |
| `raw_sellers` | `olist_sellers_dataset.csv` | **3,095** | `seller_id` (PK) |
| `raw_geolocation` | `olist_geolocation_dataset.csv` | **1,000,163** | Coordinate point observations |
| `raw_category_translation` | `product_category_name_translation.csv` | **71** | `product_category_name` (PK) |

---

## 4. Analytical Views & Dimensions

To eliminate Cartesian explosion caused by 1:many relationships and 1M+ geolocation duplicate coordinates, all transformations use strictly pre-aggregated grains before joining.

### Dimensions
* `dim_geolocation_zip` (**19,015 rows**): Deduplicates `raw_geolocation` (1,000,163 rows) down to exactly 1 row per `geolocation_zip_code_prefix`, computing average latitude and longitude and selecting deterministic representative city and state names.
* `dim_products` (**32,951 rows**): Enriched product catalog with translation fallback. Out of 32,951 products:
  * 32,328 (98.11%) officially translated via `raw_category_translation`.
  * 13 (0.04%) custom mapped for known Olist edge cases (`pc_gamer` and `portateis_cozinha_e_preparadores_de_alimentos`).
  * 610 (1.85%) preserved transparently as `missing_in_source` (0 products have NULL english categories).
* `dim_customers` (**99,441 rows**): Maps transactional `customer_id` to `customer_unique_id`, enriched with deduplicated geographical coordinates.
* `dim_unique_customers` (**96,096 rows**): True individual buyer grain, computing lifetime orders placed and primary location.
* `dim_sellers` (**3,095 rows**): Seller entity view enriched with deduplicated seller coordinates.

### Pre-Aggregated Views (Preventing Join Fan-Out)
* `agg_order_items` (**98,666 rows**): Aggregates items to 1 row per `order_id` (orders with items), calculating `total_item_price_gmv`, `total_freight_value`, `order_items_subtotal`, and item counts.
* `agg_order_payments` (**99,440 rows**): Aggregates payments to 1 row per `order_id`, calculating `total_payment_value`, maximum installments, and payment type flags.
* `agg_order_reviews` (**98,673 rows**): Aggregates reviews to 1 row per `order_id`. Separates overall `avg_review_score` from `latest_review_score` using a deterministic ranking rule:
  `ORDER BY review_answer_timestamp DESC, review_creation_date DESC, review_id DESC`.

### Unified Analytical Fact Marts
* `fct_orders_summary` (**99,441 rows**):
  * **Grain**: Exactly 1 row per `order_id` (guaranteed 1:1 match with `raw_orders`).
  * **Columns (37 total)**: Order status, purchase timestamps, cohort dates (year, year-month, date), delivery actual duration (days), estimated duration (days), delay vs. estimate (days), `is_delayed` SLA flag, customer location, items GMV, freight charges, payment totals, payment variance, average review score, and latest review score.
* `fct_order_items_detail` (**112,650 rows**):
  * **Grain**: Exactly 1 row per order item.
  * **Columns (25 total)**: Item price, item freight, product category in English, translation status, product weight/volume, seller location, customer location, and `is_interstate_delivery` cross-state flag.

---

## 5. Automated Validation & Quality Evidence

All 6 validation test suites defined in `sql/04_validation_queries.sql` were executed and verified against `ecommerce.db` in read-only mode (Execution runtime: **115.51s**):

| Test Suite | Description | Scope | Result | Status |
| :--- | :--- | :--- | :---: | :---: |
| **TEST 1** | Table Row Counts vs Source CSV Audit | 9 raw tables + 1 geo dimension | Exact match across all 10 tables | **PASSED** |
| **TEST 2** | Primary Key & Composite Key Uniqueness | Orders, customers, products, sellers, geo, items composite, payments composite, fact mart | **0 duplicate rows** across all entities | **PASSED** |
| **TEST 3** | Foreign Key & Referential Integrity | Orders→customers, items→orders, items→products, items→sellers, payments→orders, reviews→orders | **0 orphan records** | **PASSED** |
| **TEST 4** | Analytical Mart Grain & Anti-Fan-Out | `fct_orders_summary` (99,441 rows), `fct_order_items_detail` (112,650 rows), `agg_order_reviews` (98,673 rows) | 100% exact grain match | **PASSED** |
| **TEST 5** | Financial Reconciliation | Item GMV, Freight Charges, Payment Value | **0.00 discrepancy** between raw sources and fact marts | **PASSED** |
| **TEST 6** | Category Translation Coverage | Product catalog English category mapping | **0 NULL English categories** | **PASSED** |

### Verified Financial Reconciliation Totals

The financial totals were computed independently from the raw source staging tables and compared with the analytical fact view totals without hardcoding:

$$\text{Discrepancy} = \text{Fact Mart Sum} - \text{Raw Source Sum} = 0.00$$

| Financial Metric | Source Raw Table Sum (BRL) | Analytical Fact View Sum (BRL) | Absolute Discrepancy |
| :--- | :---: | :---: | :---: |
| **Item Price GMV** | R$ 13,591,643.70 | R$ 13,591,643.70 | **R$ 0.00** |
| **Freight Charges** | R$ 2,251,909.54 | R$ 2,251,909.54 | **R$ 0.00** |
| **Payment Value** | R$ 16,008,872.12 | R$ 16,008,872.12 | **R$ 0.00** |

---

## 6. Exploratory Analysis & Power BI Dashboard (Phases 2 & 3)

### Phase 2: Jupyter Exploratory Analysis (`notebooks/sales_analysis.ipynb`)
- Executed **61 notebook cells** (29 code cells, 11 analytical figures) in strictly read-only mode against `ecommerce.db`, analyzing monthly GMV and AOV stability, delivery SLA compliance vs. review ratings, customer RFM retention, category/seller Pareto concentration (HHI), and credit card installment financing (*parcelamento*) with `R$ 0.00` unexplained reconciliation variance.

### Phase 3: Power BI Interactive Dashboard (`dashboard/Olist_Ecommerce_Analytics.pbip`)
- **Semantic Model (`dashboard/Olist_Ecommerce_Analytics.Dataset/model.bim`)**: Compatibility level `1606`, `8` user tables (`6` imported CSV staging tables + calculated `dim_date` `1,096` rows + `_Measures`), `6` single-direction `1:N` relationships (zero fact-to-fact fan-out), and **45 DAX measures** across 6 display folders.
- **Last Verified Data Refresh**: Completed successfully on **18-Dec-2026** (`State=1` Ready, `0` errors across all partitions; saved in `cache.abf`, `41,632,783` bytes).
- **Imported Staging Tables (`data/processed_pbi/`)**:
  * `fct_orders_summary.csv`: **99,441** rows | `fct_order_items_detail.csv`: **112,650** rows | `fact_order_payments.csv`: **103,886** rows
  * `dim_products.csv`: **32,951** rows | `dim_sellers.csv`: **3,095** rows | `dim_customer_rfm.csv`: **96,096** rows
- **Report Design & Governance (`dashboard/Olist_Ecommerce_Analytics.Report/report.json`)**:
  * **6 Pages** (`1600 × 900`), **71 visual containers**, **40 explicit cross-filter interactions** (`18` on Page 1, `15` on Page 5, `7` on Page 6), and startup set to **Page 1 — `1. Executive Overview`** (`activeSectionIndex = 0`).
  * **Custom Theme (`OlistModernTheme.json`)**: Schema-validated theme using soft blue-grey global canvas `#E8EFF7`, outspace `#EAF0F6`, white `#FFFFFF` visual surfaces (`#DCE5F0` 1px borders), and coordinated pastel blue/teal/lavender/orange KPI cards.

| Page | Purpose | Key Filters & Safeguards |
|---|---|---|
| **1. Executive Overview** | Top-line GMV, orders, AOV, fulfillment & payment mix | Year slicer; Top 10 Categories (`FilterTop10CategoriesGMV`); 18 `visualInteractions` protecting marketplace KPIs |
| **2. Sales & Monthly Trends** | Volume vs. delivery trends, AOV stability, freight & monthly matrix | Year slicer; preserved chronological ascending `dim_date[Year Month]` sorting |
| **3. Delivery & Customer Reviews** | SLA compliance (91.89% on-time vs. 8.11% late), review penalty & state transit | Customer State slicer; non-blank `is_delayed` filter (`FilterNotBlankIsDelayed`) on rating chart |
| **4. Customer RFM Segmentation** | Retention economics (3.04% repeat buyers), segment GMV & order frequency | Segment slicer; `FilterExcludeCanceledUnavailableRFM` excluding 1,106 canceled-only entities on Donut & Table |
| **5. Product Categories & Sellers** | Top 10 categories, freight friction, SP seller dominance & seller table | Seller State slicer; `FilterTop10CategoriesGMV`; 15 `visualInteractions` protecting `(Marketplace)` KPIs |
| **6. Payments & Installments** | Payment mix, split payments, credit card installments & reconciliation | Payment Type slicer; `FilterCreditCardOnly` on installment chart; 7 `visualInteractions` protecting 7-column Reconciliation Matrix (`R$ 0.00` unexplained) |

### 12 Validated Baseline KPIs (Verified Live Post-Refresh 18-Dec-2026 & Reconciled to SQLite)

| Metric | Verified Value | Metric | Verified Value |
|---|---:|---|---:|
| **Total Orders** | **99,441** | **On-Time Delivery Rate** | **91.89%** (`88,644 / 96,470`) |
| **Merchandise GMV** | **R$ 13,591,643.70** | **Late Delivery Rate** | **8.11%** (`7,826 / 96,470`) |
| **Placed AOV** | **R$ 136.68** | **Customer Rating — On-Time** | **4.29** |
| **Delivered AOV** | **R$ 137.04** | **Customer Rating — Late** | **2.57** |
| **Total Payments** | **R$ 16,008,872.12** | **Repeat Buyers** | **2,888** (`3.04%` of valid RFM) |
| **Delivered Orders** | **96,478** | **Repeat Buyer GMV** | **R$ 750,496.42** (`5.56%` of valid GMV) |

For full page-by-page navigation instructions, see [`dashboard/PowerBI_Dashboard_User_Guide.md`](dashboard/PowerBI_Dashboard_User_Guide.md).

---

## 7. Known Data Limitations & Metric Boundaries

To maintain rigorous data integrity, the following business metrics are explicitly **excluded** because the source data lacks necessary telemetry:

1. **Profit & Profit Margins**: Cost of Goods Sold (COGS) and supplier wholesale prices are not provided in the dataset.
2. **Customer Acquisition Cost (CAC) & ROAS**: Ad spend, marketing channels, and campaign costs are not tracked.
3. **Inventory Turnover & Stock Levels**: Warehouse stock ledgers and replenishment logs are absent.
4. **Funnel Conversion Rate**: Website visitor traffic, page impressions, and session telemetry are absent.
5. **Refunds Ledger**: While `order_status = 'canceled'` is tracked, a dedicated refund transaction/credit-note ledger is not present.
6. **Payment vs. Item Subtotal Variance**: Across the dataset, recorded payments (R$ 16,008,872.12) exceed items subtotal (R$ 15,843,553.24) by R$ 165,318.88, fully reconciled across three disclosed components (unfulfilled paid orders `+R$ 162,591.95`, matched-order residual `+R$ 2,870.39`, and 1 delivered order without payment `-R$ 143.46`, leaving **R$ 0.00** unexplained). Additionally, this 2016–2018 dataset predates Pix (launched late 2020), and lacks voucher issuance sources, interest-rate (*sem juros* vs. interest-bearing) splits, and merchant MDR fees.

---

## 8. Project File Inventory

* `ecommerce.db`: Primary SQLite database file (194,441,216 bytes).
* `ecommerce.db.bak`: Verified backup checkpoint (194,441,216 bytes).
* `sql/01_create_schema.sql`: Staging table DDL and B-tree indexes.
* `sql/02_cleaning_and_dimensions.sql`: Dimension views with deduplicated geolocation.
* `sql/03_aggregated_marts.sql`: Grain pre-aggregations and analytical fact views.
* `sql/04_validation_queries.sql`: Automated validation test suite (materialized CTE reconciliation).
* `sql/04_validation_queries.sql.bak`: Backup of initial validation queries script.
* `sql/05_business_queries.sql`: Executive business SQL queries (revenue, SLAs, RFM, Pareto).
* `sql/export_pbi_data.py`: Strictly read-only exporter producing the 6 Power BI staging CSVs.
* `data/processed_pbi/`: 6 curated Power BI staging CSV tables (`fct_orders_summary.csv`, `fct_order_items_detail.csv`, `fact_order_payments.csv`, `dim_products.csv`, `dim_sellers.csv`, `dim_customer_rfm.csv`).
* `notebooks/sales_analysis.ipynb`: Executed Phase 2 exploratory data analysis notebook (61 cells, 11 figures).
* `dashboard/Olist_Ecommerce_Analytics.pbip`: Power BI Project entry point (opens on Page 1).
* `dashboard/Olist_Ecommerce_Analytics.Dataset/model.bim`: Tabular semantic model (8 tables, 6 relationships, 45 DAX measures).
* `dashboard/Olist_Ecommerce_Analytics.Report/report.json`: 6-page, 71-visual report layout with 40 interactions.
* `dashboard/Olist_Ecommerce_Analytics.Report/StaticResources/RegisteredResources/OlistModernTheme.json`: Global theme (`#E8EFF7` page background, `#EAF0F6` outspace).
* `dashboard/PowerBI_Dashboard_User_Guide.md`: Dashboard navigation, filtering, and safe refresh guide.
* `dashboard/DAX_Measures_and_Model_Guide.md`: Complete semantic model and DAX measures reference.
* `PROJECT_CHECKPOINT.md`: Technical checkpoint, SHA-256 manifest, and maintenance history.

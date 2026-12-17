# Project Checkpoint: Phase 2, Steps 1–6 Completion & Sign-Off

**Date**: 2026-12-18  
**Status**: Phase 1–3 Complete — Visual Redesign (Pages 1–6), Theme Standardization (`#E8EFF7`), Controlled Refresh (18-Dec-2026), Live Model KPI Verification & Startup Fix Complete  
**Workspace**: `G:\Ecommerce-Sales-analysis`  

---

## 1. Project Purpose & Scope
This project analyzes the public Olist Brazilian E-Commerce dataset (~100,000 real customer orders from 2016 to 2018). The objective is to build a reliable analytics pipeline from raw staging tables to analytical dimensional models, followed by exploratory data analysis, business metric computation (AOV, delivery SLA, customer RFM segmentation, product category performance, seller concentration, payment methods & installment financing), and an interactive executive dashboard.

---

## 2. Completed Phase 1 Work (SQL Data Architecture & Modeling)
- **Staging Ingestion**: All 9 raw Olist CSVs ingested into `ecommerce.db` (194,441,216 bytes).
- **Deduplicated Geolocation**: Created `dim_geolocation_zip` (19,015 zip prefixes, averaged coordinates).
- **Enriched Dimensions**: `dim_products` (32,951 rows), `dim_customers` (99,441 rows), `dim_unique_customers` (96,096 rows), `dim_sellers` (3,095 rows).
- **Pre-Aggregated Marts**: `agg_order_items` (98,666 rows), `agg_order_payments` (99,440 rows), `agg_order_reviews` (98,673 rows).
- **Analytical Fact Marts**: `fct_orders_summary` (99,441 rows), `fct_order_items_detail` (112,650 rows).
- **Automated Validation Suite**: All 6 validation suites passed with **0.00 discrepancy** across item GMV (R$ 13.59M), freight charges (R$ 2.25M), and payment value (R$ 16.01M).

---

## 3. Completed Phase 2 Work (Jupyter Notebook Analysis in `notebooks/sales_analysis.ipynb`)

### Step 1: Read-Only Setup & Verification (Cells 1–13)
- Safe read-only connection with `?mode=ro` and `PRAGMA query_only = ON`.
- Catalog inspection of all 9 staging tables and 10 analytical views.
- 5-row sample inspection of `fct_orders_summary`.
- Column data types, null-value inventory, and baseline summary statistics.

### Step 2: Executive Sales Performance & Monthly Trends (Cells 14–25)
- Monthly order volume, item GMV, AOV (`aov_placed` and `aov_delivered`), and MoM growth rate calculated across 25 months.
- Isolated continuous core operational window (`2017-01` to `2018-08`, 20 consecutive months, 99.6% of GMV).
- Confirmed AOV stability (mean: R$ 137.52), proving top-line growth was transaction volume-driven rather than ticket inflation.
- Visualized GMV trajectory, Black Friday 2017 super-peak (R$ 1.01M, +52.1% MoM), and fulfillment consistency (Figure 1 & Figure 2).

### Step 3: Delivery SLA Performance & Customer Experience (Cells 26–35)
- Audited delivery population: 96,478 delivered orders; 8 missing delivery dates excluded; 96,470 analyzed.
- Actual duration: Median 10.2 days (mean 12.6 days); Promised estimate: Median 23.2 days (mean 23.7 days).
- Olist's conservative buffering strategy: Typical order arrived **11.9 days earlier than estimated**.
- Overall SLA compliance: **91.89% On-Time / Early (88,644 orders)** vs. **8.11% Late / Delayed (7,826 orders)**.
- Customer satisfaction impact: On-time deliveries averaged **4.29 / 5.0 stars** (62.4% 5-star), while late deliveries plunged to **2.57 / 5.0 stars** (-1.72 star penalty, 46.1% 1-star).
- Visualized transit distribution, SLA variance, star rating comparison, and monthly on-time trajectory identifying Black Friday (85.7%) and March 2018 postal disruption (78.6%) (Figure 3 & Figure 4).

### Step 4: Customer Analytics & RFM Segmentation (Cells 36–46)
- Distinguished `customer_id` transaction tokens (99,441) from `customer_unique_id` individual entities (96,096 all; 94,990 valid orders).
- Discovered that **96.96% of customers (92,102) are one-time buyers**, with only **3.04% (2,888) returning for repeat orders** (accounting for 5.56% of GMV).
- Conclusively resolved the Step 2 growth driver: Olist's rapid expansion was propelled by **continuous top-of-funnel customer acquisition**, not customer retention.
- Constructed RFM segmentation with reference date `2018-10-18`:
  - *At-Risk High-Value Customers*: 22,432 customers (23.6%), **38.99% of GMV (R$ 5.26M)**, average recency 414.8 days (~14 months).
  - *Standard One-Time / Hibernating*: 35,075 customers (36.9%), **27.50% of GMV (R$ 3.71M)**.
  - *Recent High-Value Spenders*: 11,324 customers (11.9%), **19.82% of GMV (R$ 2.67M)**, average recency 108.0 days.
  - *Promising Recent Buyers*: 23,271 customers (24.5%), **8.12% of GMV (R$ 1.10M)**.
  - *Champions (High-Spend Repeaters)*: 1,340 customers (1.4%), **2.98% of GMV (R$ 402k)**, average spend R$ 300.30, 2.17 orders.
  - *Loyal Repeat Buyers*: 1,548 customers (1.6%), **2.58% of GMV (R$ 348k)**, average spend R$ 224.87, 2.07 orders.
- Visualized repeat buyer order distribution, segment customer vs. GMV share, and 2D strategic RFM matrix bubble chart (Figure 5, Figure 6, Figure 7).

### Step 5: Product Category Performance & Seller Concentration Analysis (Cells 47–53)
- **Product Category Economics**:
  - Reconciled all 112,650 order items and R$ 13,591,643.70 GMV across 74 categories with **R$ 0.00 discrepancy**.
  - Catalog translation coverage: 71 official translations, 2 custom domain translations (`pc_gamer`, `portable_kitchen_food_preparers`), and 1 transparently disclosed unclassified category (610 products, 1,603 items, R$ 179,535.28 GMV, 1.32%) with zero silent omissions.
  - Top 10 categories account for **62.36% of marketplace GMV** (R$ 8.48M): `health_beauty` (R$ 1.26M, 9.26%), `watches_gifts` (R$ 1.21M, 8.87%), and `bed_bath_table` (R$ 1.04M, 7.63%).
  - Unit Price vs. Freight Economics: Freight burden varies from low-friction categories like `watches_gifts` (8.3%) to high-friction bulky categories like `furniture_decor` (23.7%) and `garden_tools` (20.4%).
  - Category Growth Trends: Health & Beauty surged nearly tenfold from Jan 2017 to Aug 2018. Watches & Gifts exhibited major seasonal spikes at Black Friday (Nov 2017) and Mother's Day (May 2018).
- **Seller Concentration & Pareto Distribution**:
  - Reconciled all 3,095 active merchant accounts fulfilling 112,650 items and R$ 13,591,643.70 GMV with **R$ 0.00 discrepancy**.
  - Top 10 sellers fulfill R$ 1,787,241.74 GMV (**13.15% of total GMV**). Largest merchant holds only a **1.69% market share** (R$ 229,472.63 GMV).
  - **Observed Seller Concentration (Close to 80/20 Pattern)**:
    - *Top 1% of sellers* (31 sellers): **26.07% of total GMV** (R$ 3.54M).
    - *Top 5% of sellers* (155 sellers): **53.30% of total GMV** (R$ 7.24M).
    - *Top 10% of sellers* (310 sellers): **67.56% of total GMV** (R$ 9.18M).
    - *Top 20% of sellers* (619 sellers): **82.69% of total GMV** (R$ 11.24M).
    - *Bottom 50% of sellers* (1,547 sellers): only **3.21% of total GMV** (R$ 436.9k).
  - **Herfindahl-Hirschman Index (HHI on 0–10,000 Scale)**:
    - $\text{Seller HHI} = 35.69$: Low concentration across registered merchant accounts ($35.7 \ll 1,500$ regulatory reference benchmark).
    - $\text{Category HHI} = 488.29$: Well below the 1,500 threshold, confirming healthy category diversity.
    - *Methodological Qualifications*: The DOJ/FTC 1,500 HHI threshold is a competition-policy reference benchmark from merger guidelines, serving here as a descriptive reference point rather than a formal legal antitrust assessment. A low merchant-ID HHI indicates dispersed seller accounts, but does not prove the absence of tacit collusion, does not guarantee pricing-power constraints in specific sub-niches, and does not eliminate supply-shock risks where merchants share common wholesale distributors or key logistics routes.
- **Visualizations**: Figure 8 (Product Category Performance Dashboard) and Figure 9 (Seller Concentration & Pareto Distribution).

### Step 6: Consumer Payment Behavior & Installment Analysis (Cells 54–60)
- **Payment Method Distribution & Order Mix**:
  - Analyzed all 103,886 payment records across 99,440 distinct orders totaling **R$ 16,008,872.12** in payments.
  - **Credit Card**: Primary payment method on Olist, capturing **78.34% of total payment value (R$ 12,542,084.19)** across **76,505 distinct orders (76.94% of orders with payments)** with an average ticket of **R$ 163.32** per payment record (R$ 163.94 per order).
  - **Boleto Bancário**: Second-largest payment method, commanding **17.92% of payment value (R$ 2,869,361.27)** across **19,784 distinct orders (19.90%)** with an average ticket of **R$ 145.03**. Every boleto transaction in the dataset is strictly a single upfront transaction (1 installment).
  - **Vouchers**: Account for **2.37% of payment value (R$ 379,436.87)** across **3,866 distinct orders**, with an average ticket of **R$ 65.70** per record (R$ 98.15 per voucher-using order). Characterized by multi-payment splitting (5,775 payment records across 3,866 orders, averaging 1.49 vouchers per order). The dataset records transaction values but does not track voucher issuance source (promotional codes, gift cards, or customer compensation).
  - **Debit Cards**: Minor share capturing **1.36% of payment value (R$ 217,989.79)** across **1,528 orders (1.54%)**, with an average ticket of **R$ 142.57** per record. Note that this 2016–2018 dataset predates the rollout of Brazil's instant payment system (Pix, launched late 2020), so Pix does not appear in this dataset.
- **Credit Card Installment Financing (*Parcelamento*)**:
  - **66.85% of credit card transactions (51,338 records)** are financed across multiple installments (2x to 24x), generating **80.54% of credit card GMV (R$ 10.10M)**.
  - Summary Statistics: Mean: **3.51 installments**; Median: **3.0 installments**; IQR: **1.0 to 5.0**.
  - **Observed Ticket Size Scaling Across Installment Schedules**:
    - Strong positive empirical association between installment count and average order ticket:
      - *1x (Single Payment)*: R$ 95.87 average ticket (33.15% of records).
      - *2x - 3x Installments*: R$ 134.23 average ticket (29.79% of records; R$ 56.25/mo average commitment).
      - *4x - 6x Installments*: R$ 181.32 average ticket (21.17% of records; R$ 38.16/mo average commitment).
      - *7x - 10x Installments*: R$ 333.83 average ticket (15.45% of records; R$ 37.37/mo average commitment). Peak at 10x ceiling: **R$ 415.09** (5,328 transactions, R$ 2.21M).
      - *11x - 24x Installments*: R$ 358.34 average ticket (0.44% of records; R$ 24.43/mo average commitment; up to R$ 615.80 at 20x).
    - *Methodological Qualification*: Across all installment brackets, the calculated average monthly payment per installment sits between R$ 35.88 and R$ 56.40. However, this empirical association does not establish causality; the dataset contains no data on customer income, wealth, liquid assets, credit limits, or alternative financing choices to prove causality or an affordability mechanism.
  - **Promotional Clustering**: Pronounced spikes at retailer round-number thresholds: **1x (33.2%)**, **3x (13.6%)**, **6x (5.1%)**, **8x (5.6%)**, and **10x (6.9%)**. Exactly 2 anomalous records (R$ 188.63 total) record 0 installments.
- **Order-Level Payment Structure**:
  - **97.02% of orders (96,479)** are settled with a single payment method.
  - **2.98% of orders (2,961)** use multi-payment split transactions (predominantly gift/promotional vouchers split with credit cards).
- **Financial Reconciliation Disclosed**:
  - Total Payments: **R$ 16,008,872.12**
  - Items Gross (Merchandise + Freight): **R$ 15,843,553.24**
  - Net Variance: **R$ 165,318.88 (1.03%)**, completely accounted for by three disclosed components:
    - *Component 1*: 775 orders (R$ 162,591.95 across 830 payment records) with payment authorizations but no items fulfilled due to cancellation (164 orders) or merchant unavailability (603 orders).
    - *Component 2*: A net empirical residual of +R$ 2,870.39 across 98,665 matched orders (103,056 payment records). 98,089 orders (99.42%) match exactly ($|\Delta| \le \text{R\$\ } 0.001$), 367 orders have payments exceeding items gross by +R$ 3,071.17, and 209 orders have payments below items gross by -R$ 200.78 (net: $+3,071.17 - 200.78 = +2,870.39$). Because the dataset lacks line-item coupon, promotional discount, financing surcharge, or tax fields, this variance is reported strictly as an empirical residual.
    - *Component 3*: 1 delivered order (`bfbd0f9bdef84302105ad712db648a6c`) without a payment record (-R$ 143.46 across 3 items).
    - Sum: $162,591.95 + 2,870.39 - 143.46 = 165,318.88$, leaving **R$ 0.00 unexplained**.
- **Visualizations**:
  - Figure 10: Consumer Payment Methods & Multi-Payment Mix Dashboard (Donut chart of payment mix, horizontal bar chart of ticket sizes, log-scale bar chart of split payments).
  - Figure 11: Credit Card Installment Distribution & Ticket Size Scaling (Frequency distribution 1x–24x with promotional spike callouts, and line chart of observed ticket scaling across payment schedules).
- **Analytical Boundaries**:
  - Clarified that installment count indicates payment schedule duration, not an interest rate or financing fee (*sem juros* vs interest-bearing cannot be separated).
  - Dataset does not record merchant processing fees (MDR), gateway costs, payment authorization success rates, checkout abandonment, or customer credit risk scores.

---

## 4. Completed Phase 3 Work (Power BI Analytical Staging & Architecture)

### Step 1: Curated Analytical Staging Export (`sql/export_pbi_data.py`)
- **Extraction Protocol**: Executed Python export script connecting to `ecommerce.db` strictly via `?mode=ro` with `PRAGMA query_only = ON`.
- **Database Safety**: Database file size verified at exactly **194,441,216 bytes** both pre- and post-export. No database tables, raw CSVs, or existing SQL files were modified.
- **Export Destination**: `data/processed_pbi/` containing 6 curated analytical CSV tables exported with UTF-8 encoding, deterministic row ordering, and nulls preserved as empty strings (`na_rep=''`).
- **Export Manifest & SHA-256 Checksums**:
  1. `fct_orders_summary.csv`: **99,441 rows**, 37 columns, 40,709,880 bytes  
     *Primary Key*: `order_id` (100% unique)  
     *SHA-256*: `fcaeb05389a397798d296ab6c4d93185eac4ce6a932d53c1d5b340731a64ea05`
  2. `fct_order_items_detail.csv`: **112,650 rows**, 25 columns, 39,413,608 bytes  
     *Primary Key*: Composite (`order_id`, `order_item_id`) (100% unique)  
     *Validated Totals*: Merchandise GMV **R$ 13,591,643.70**, Freight **R$ 2,251,909.54**  
     *SHA-256*: `d32e98549197e072ed76bd3b49f251eecf4f4f24fb0ded1cbb38a9ad5ab5f48e`
  3. `fact_order_payments.csv`: **103,886 rows**, 5 columns, 5,737,249 bytes  
     *Primary Key*: Composite (`order_id`, `payment_sequential`) (100% unique)  
     *Validated Total*: Customer Payments **R$ 16,008,872.12**  
     *SHA-256*: `5a1fb864dc7c4492f5a110b92740aae1689178d307fa68e1bacd89654974fc66`
  4. `dim_products.csv`: **32,951 rows**, 12 columns, 4,219,959 bytes  
     *Primary Key*: `product_id` (100% unique)  
     *Validated Coverage*: Exactly 74 distinct English categories (zero silent omissions)  
     *SHA-256*: `f3f650b2d954d5525d08e73d0ac6dab993ee008f83316cbe5646f54a82c2a5b4`
  5. `dim_sellers.csv`: **3,095 rows**, 6 columns, 233,984 bytes  
     *Primary Key*: `seller_id` (100% unique)  
     *SHA-256*: `3deaa90323a04d6a9b24f95c2dbff267f438fdb52dec756c62c6669e86dd33ab`
  6. `dim_customer_rfm.csv`: **96,096 rows**, 12 columns, 10,758,571 bytes  
     *Primary Key*: `customer_unique_id` (100% unique)  
     *Validated Populations*: 94,990 valid RFM customers (98,207 valid orders, R$ 13,494,400.74 GMV) + 1,106 excluded entities (0 valid orders, assigned to `"Excluded (Canceled/Unavailable Only)"`)  
     *Segment Counts*: Champions (1,340), Loyal (1,548), At-Risk High-Value (22,432), Recent High-Value (11,324), Promising (23,271), Standard One-Time (35,075)  
     *SHA-256*: `c3c2918c75b89d7b6b86d428e688fcee8cf08a71481e89189f2b30219bf8ac8c`
- **File Integrity Clarification**: These SHA-256 hashes certify the bit-level integrity and immutability of the exported CSV staging artifacts; they represent export integrity rather than a direct database hash.

### Step 2: Star Schema Modeling & DAX Measures Table (`dashboard/Olist_Ecommerce_Analytics.pbip`)
- **Authoring Methodology**: Created standard Microsoft Power BI Project (`.pbip`) and Tabular Model (`model.bim`, compatibility level 1567) supported natively by Power BI Desktop (Version 2.156.951.0). Avoided unsupported binary `.pbix` reverse-engineering.
- **Model Architecture**:
  - **Tables (8 total)**: 6 CSV imported staging tables (`fct_orders_summary`, `fct_order_items_detail`, `fact_order_payments`, `dim_products`, `dim_sellers`, `dim_customer_rfm`), 1 calculated date table (`dim_date` covering 2016-01-01 to 2018-12-31, marked as date table), and 1 dedicated measure container (`_Measures`).
  - **Single-Direction 1:N Relationships (6 total)**:
    1. `dim_date[Date]` (1) $\rightarrow$ `fct_orders_summary[purchase_date]` (N) [0 missing keys]
    2. `dim_customer_rfm[customer_unique_id]` (1) $\rightarrow$ `fct_orders_summary[customer_unique_id]` (N) [0 missing keys]
    3. `fct_orders_summary[order_id]` (1) $\rightarrow$ `fct_order_items_detail[order_id]` (N) [0 missing keys]
    4. `fct_orders_summary[order_id]` (1) $\rightarrow$ `fact_order_payments[order_id]` (N) [0 missing keys]
    5. `dim_products[product_id]` (1) $\rightarrow$ `fct_order_items_detail[product_id]` (N) [0 missing keys]
    6. `dim_sellers[seller_id]` (1) $\rightarrow$ `fct_order_items_detail[seller_id]` (N) [0 missing keys]
  - **Grain Isolation**: No direct join between items and payments; both connect via `fct_orders_summary` at the order grain, preventing fan-out and grain mismatch.
  - **Customer RFM Behavior**: Unfiltered model retains all 99,441 placed orders and 96,096 customer entities. Slicing on RFM segments propagates single-direction filters down to orders, items, and payments.
- **DAX Measures Catalog (45 measures across 6 display folders)**:
  - *Folder 01 (Overview & Top-Line)*: Total Orders (99,441), Delivered Orders (96,478), Valid Orders (98,207), Total Items (112,650), Payment Records (103,886), Unique Customers (96,096), Valid RFM Customers (94,990), Merchandise GMV (R$ 13,591,643.70), Valid Order GMV (R$ 13,494,400.74), Freight (R$ 2,251,909.54), Items Gross (R$ 15,843,553.24), Customer Payments (R$ 16,008,872.12), Payment vs Items Variance (+R$ 165,318.88), Placed AOV (R$ 136.68), Delivered AOV (R$ 137.04), Valid AOV (R$ 137.41).
  - *Folder 02 (Delivery & SLA)*: Analyzed Deliveries (96,470), On-Time Deliveries (88,644), Late Deliveries (7,826), On-Time Rate (91.89%), Late Rate (8.11%), Avg Actual Delivery Days (12.6), Avg Estimated Delivery Days (23.7), Avg Review Score Overall (4.09), Avg Review Score On-Time (4.29), Avg Review Score Late (2.57).
  - *Folder 03 (Payments & Installments)*: Orders With Payments (99,440), Single-Payment Orders (96,479, 97.02%), Split-Payment Orders (2,961, 2.98%), Split Share (2.98%), Credit Card Payments (R$ 12,542,084.19, 78.34%), Boleto Payments (R$ 2,869,361.27, 17.92%), Voucher Payments (R$ 379,436.87, 2.37%), Debit Card Payments (R$ 217,989.79, 1.36%), Multi-Installment Credit Card Value (R$ 10,101,450.13, 80.54% of CC).
  - *Folder 04 (Customer RFM & Retention)*: One-Time Buyers (92,102, 96.96%), Repeat Buyers (2,888, 3.04%), Repeat Buyer Share (3.04%), Repeat Buyer GMV (R$ 750,496.42, 5.56%), Repeat Buyer GMV Share (5.56%).
  - *Folder 06 (Financial Reconciliation)*: Signed Comp 1 (+R$ 162,591.95), Signed Comp 2 (+R$ 2,870.39), Signed Comp 3 (-R$ 143.46), Total Explained Variance (+R$ 165,318.88), Unexplained Variance (R$ 0.00).
- **Benchmark Validation**: All 38 benchmark targets validated with **0.00 discrepancy** against source tables.
- **Generated Step 2 Artifacts**:
  1. `dashboard/Olist_Ecommerce_Analytics.pbip` (PBIP manifest)
  2. `dashboard/Olist_Ecommerce_Analytics.Dataset/definition.pbism` (Dataset metadata)
  3. `dashboard/Olist_Ecommerce_Analytics.Dataset/model.bim` (TOM JSON model with 8 tables, 6 relationships, 45 DAX measures)
  4. `dashboard/Olist_Ecommerce_Analytics.Report/definition.pbir` & `report.json` (Report definition)
  5. `dashboard/power_query_m_scripts.m` (Standalone Power Query M extraction code for all 6 staging tables)
  6. `dashboard/DAX_Measures_and_Model_Guide.md` (Complete architectural, relational, and DAX documentation)

### Step 3: Interactive Visual Layout & 6 Dashboard Pages (`dashboard/Olist_Ecommerce_Analytics.Report/report.json`)
- **Authoring Methodology**: Created 6 complete, interactive report pages with 71 visual containers conforming strictly to the Power BI Project (`.pbip`) JSON layout specification.
- **Visual Validation Suite (`scratch/validate_report_json.py`)**: All 71 visual containers validated with **0 errors**, confirming that every measure and column reference matches `model.bim` and preserves strict grain isolation without fact-to-fact fan-out.
- **Six Completed Dashboard Pages**:
  1. *1. Executive Overview* (12 visuals): Top-line KPI cards, Monthly GMV trajectory line chart, fulfillment status mix donut chart, top 10 product categories bar chart, payment method mix donut chart, interactive Year slicer.
  2. *2. Sales & Monthly Trends* (11 visuals): Volume scaling vs. delivery trajectory, AOV stability band line chart (R$ 123.70 to R$ 150.39), monthly freight bar chart, month-by-month operational performance matrix table, Year slicer.
  3. *3. Delivery & Customer Reviews* (12 visuals): SLA compliance donut chart (91.89% on-time vs. 8.11% late), customer rating impact column chart (4.29 vs. 2.57 stars, -1.72 star penalty), monthly on-time trajectory line chart, state-by-state transit duration bar chart, State slicer.
  4. *4. Customer RFM Segmentation* (12 visuals): Segment customer count bar chart, GMV contribution donut chart (At-Risk High-Value: 39% GMV; Champions: 3% GMV), order frequency distribution column chart, RFM segment economics matrix table, Segment slicer.
  5. *5. Product Categories & Sellers* (12 visuals): Top categories by GMV bar chart (Health & Beauty, Watches & Gifts, Bed Bath Table), category freight friction bar chart, merchant volume by state column chart, top seller accounts performance matrix table, Seller State slicer.
  6. *6. Payments & Installments* (12 visuals): Payment method value mix donut chart (Credit Card 78.3%, Boleto 17.9%), single vs. multi-payment combinations donut chart, credit card installment schedule distribution column chart (spikes at 1x, 3x, 6x, 8x, 10x), full financial reconciliation matrix table, Payment Type slicer.
- **User Guide Delivery**: Created `dashboard/PowerBI_Dashboard_User_Guide.md` detailing visual specifications, metric definitions, interactive features, and step-by-step instructions for opening the project in Power BI Desktop.
- **Visual Layout Polish & 1600x900 Canvas Remediation (Completed 2026-11-01)**:
  - Re-architected all 6 dashboard pages from cramped 1280x720 canvas to modern widescreen **1600 × 900** resolution.
  - Preserved 100% of the 71 visual containers, existing DAX measure references, queries, filters, and slicer bindings.
  - Header & Slicers: Header banner expanded to 1310px wide with a clean 20px gap to the 222px dropdown slicer, eliminating horizontal crowding.
  - KPI Cards: Height increased to 96px (from 78px) and card widths expanded to 245–246px (6 cards) and 297–300px (5 cards), eliminating callout truncation and vertical clipping. Configured 22pt Segoe UI Semibold callout values and 10.5pt subtitles.
  - Charts & Visual Containers: Middle charts expanded to 330px height, and bottom charts/matrix tables expanded to 334px height. Generous horizontal dimensions (580px to 952px) accommodate Brazilian state labels, category names, and multi-column matrix tables without tight scrollbars.
  - Automated Coordinate & Collision Validation: 100% of 71 visuals validated with **0 schema errors**, **0 bounding-box collisions**, and **0 canvas boundary violations**.
  - Backup & Rollback: Prior to modification, created full backup `dashboard_backup_layout_pre_polish_20261101/` and `report.json.bak`.
- **Power BI KPI Data Issue Audit & Correction (Completed 2026-11-12)**:
  - Audited reported KPI discrepancies on Executive Overview: Merchandise GMV showing R$ 632.25K (expected R$ 13.59M), Placed AOV showing R$ 6.36 (expected R$ 136.68), and Delivered AOV showing R$ 6.38 (expected R$ 137.04).
  - Traced end-to-end data pipeline from SQLite (`ecommerce.db`) -> CSV Staging (`data/processed_pbi/*.csv`) -> Power Query M -> Tabular Semantic Model (`model.bim`) -> DAX Measures -> Report Visuals (`report.json`).
  - Mathematically identified exact root cause: R$ 632,248.66 is the exact sum of `item_price` for product category `housewares` (`utilidades_domesticas`, 6,964 items). When divided by total orders (99,441) and delivered orders (96,478), it produces R$ 6.36 and R$ 6.38 respectively.
  - Identified report structure and cache issues: `report.json` had scrambled section arrays (`Section_Categories_Sellers` at index 0, `Section_Executive_Overview` at index 3 with `ordinal: null`), and `"activeSectionIndex": 1` (opening on Page 4). Local VertiPaq cache `cache.abf` (dated 2026-10-30) retained stale cached state.
  - Corrected `report.json`: Restructured sections array to canonical 0-5 order with explicit `ordinal: 0` for `Section_Executive_Overview`, set `"activeSectionIndex": 0`, and verified all 71 visual containers remain 100% intact with zero coordinate or schema errors.
  - Backed up `cache.abf` and provided clear desktop refresh procedures.

### Step 4: Functional QA Remediation, Page 4 RFM Fix & Startup Page Verification (Completed 2026-12-16)
- **Current Verified Project State**:
  - **Power BI Project**: `dashboard/Olist_Ecommerce_Analytics.pbip` (PBIR-Legacy v5.66 report format; Tabular `model.bim` compatibility level 1567).
  - **Report Canvas & Structure**: All **6 pages** (`1600.0 × 900.0` canvas) and **71 visual containers** (`35` cards, `6` donuts, `6` slicers, `6` textboxes, `5` clustered bar charts, `5` clustered column charts, `4` line charts, `4` tables) intact and verified in Power BI Desktop.
  - **Semantic Model**: `8` tables, `6` single-direction `1:N` relationships, `45` DAX measures intact (`0` model changes required during Page 4/startup fixes).
  - **Verified Benchmark Consistency**: Total Orders (`99,441`), Delivered Orders (`96,478`), Merchandise GMV (`R$ 13,591,643.70`), Customer Payments (`R$ 16,008,872.12`), Placed AOV (`R$ 136.68`), Delivered AOV (`R$ 137.04`), On-Time SLA Rate (`91.89%`), Repeat Buyers (`2,888`), Multi-Installment CC (`R$ 10,101,450.13`), Financial Reconciliation Variance (`+R$ 165,318.88` explained, `R$ 0.00` unexplained).
- **Phase 1 Critical Cross-Filtering & Interaction Fixes**:
  - **Page 1 (`Section_Executive_Overview`)**: Added `18` explicit `visualInteractions` rules from Top 10 Product Categories (`16ba7633b97442a0867f`, 9 targets) and Payment Method Value Breakdown (`a3da0d791d32428fa16b`, 9 targets) so category/payment selections no longer distort marketplace-level order, delivery, or AOV KPI cards.
  - **Page 5 (`Section_Categories_Sellers`)**: Added `15` explicit `visualInteractions` rules across Seller State slicer (`bbddd5e857e34c469b89`) and seller/category visuals protecting the 3 marketplace-level KPI cards (`ca8c5f7e97264c7eb20f` *Total Placed Orders (Marketplace)*, `f216bff313ed48eab382` *Delivered Orders (Marketplace)*, `78fba7e32abb41a6879f` *Delivered AOV (Marketplace)*), preventing mixed seller/marketplace AOV distortion.
  - **Page 6 (`Section_Payments_Installments`)**: Added `7` explicit `visualInteractions` rules across Payment slicer (`fa37ee631d784dd9af77`) and payment visuals protecting *Marketplace Financial Reconciliation Matrix* (`5251da51164c4c4a87df`) and *Order Payment Method Combinations* (`164c84bb7f334d5f9203`) so marketplace reconciliation maintains `R$ 0.00` unexplained discrepancy.
- **Phase 2 QA Corrections**:
  - **Pages 1 & 5 Top 10 Category Filters**: Added genuine `TopN` (`Top 10` ordered descending by `_Measures.Merchandise GMV`) visual filters (`FilterTop10CategoriesGMV`) on `16ba7633b97442a0867f` and `787f071ea1a44b209817`.
  - **Page 2 Monthly Freight Chronological Sort**: Configured ascending `dim_date.Year Month` sorting on *Monthly Freight Revenue Trajectory* (`b47a86faa5e74256908b`).
  - **Page 3 Rating Blank Exclusion**: Added `Advanced` `Not null` visual filter (`FilterNotBlankIsDelayed`) on `fct_orders_summary[is_delayed]` in *Customer Rating Impact* (`89904b9e9ed24ab19605`).
  - **Page 6 Credit-Card Filter & Reconciliation Matrix Layout**: Added `Categorical` `'credit_card'` filter (`FilterCreditCardOnly`) on *Credit Card Installment Distribution* (`ae97d8f2729841a88921`); configured 7 concise column headers/widths (`autoSizeColumnWidth: false`) and disabled duplicate totals on *Marketplace Financial Reconciliation Matrix* (`5251da51164c4c4a87df`).
  - **Benchmark Typo Correction**: Updated multi-installment credit card benchmark typo from `R$ 10,102,400.91` to `R$ 10,101,450.13` in `model.bim` metadata description and Section 3 above.
- **Page 4 Customer RFM Fix (`Section_Customer_RFM`)**:
  - Switched both *RFM Segment Strategic Economics & Ticket Profiles* Table (`2a8cd47f71904584a18f`) and *GMV Contribution by RFM Segment* Donut (`943a2f0961e84f27827b`, preserving position `x=800.0`) from `[Merchandise GMV]` to `[Valid Order GMV]`.
  - Added valid PBIR-Legacy `Categorical` `Not`/`In` visual-level exclusion filters (`FilterExcludeCanceledUnavailableRFM`) on `dim_customer_rfm[customer_segment]` excluding `"Excluded (Canceled/Unavailable Only)"` so both visuals render only the 6 valid RFM segments; verified in Power BI Desktop GUI.
- **Startup Page Fix (`activeSectionIndex = 0`)**:
  - Updated `config.activeSectionIndex` in `report.json` from `3` to `0`, restoring default opening view to **Page 1 — `1. Executive Overview`** (`Section_Executive_Overview`, `ordinal: null -> 0`); verified in Power BI Desktop GUI.

### Step 5: Visual Redesign, Global Theme Standardization, Controlled Refresh & Final QA (2026-12-16 to 2026-12-18)
- **Visual Redesign Across All 6 Report Pages (`report.json`, 71 Visuals)**:
  - Restyled Pages 1–6 sequentially (`Section_Executive_Overview`, `Section_Sales_Monthly_Trends`, `Section_Delivery_Reviews`, `Section_Customer_RFM`, `Section_Categories_Sellers`, `Section_Payments_Installments`) with consistent `1600 × 900` executive layout, white `#FFFFFF` chart/table/banner surfaces (`#DCE5F0` 1px borders, `8px` radius), coordinated pastel blue/teal/lavender/orange KPI cards (`21pt` `#0F172A` values, `10pt` `#334155` titles), and readable `Segoe UI` / `Segoe UI Semibold` typography.
  - Preserved `100%` of visual IDs, coordinates, dimensions, DAX measure bindings, `prototypeQuery` definitions, sorting (including Page 2 ascending `dim_date[Year Month]`), `6` visual-level filters (`FilterTop10CategoriesGMV` on Pages 1 & 5, `FilterNotBlankIsDelayed` on Page 3, `FilterExcludeCanceledUnavailableRFM` on Page 4, `FilterCreditCardOnly` on Page 6), `40` `visualInteractions` (`18` Page 1 + `15` Page 5 + `7` Page 6), and the 7-column Page 6 Reconciliation Matrix (`columnProperties` aliases, `columnWidth`, and no duplicate `total` row).
- **Global Theme Standardization (`dashboard/Olist_Ecommerce_Analytics.Report/StaticResources/RegisteredResources/OlistModernTheme.json`)**:
  - Updated `visualStyles.page["*"].background[0].color.solid.color` from `#F4F7FA` to `#E8EFF7` while preserving `outspace` (`#EAF0F6`), data colors, text classes, and all other theme rules so the `#E8EFF7` canvas persists across Power BI Desktop saves.
  - Validated `OlistModernTheme.json` against Power BI Desktop's installed `reportThemeSchema` (`desktop.reportThemeSchema.json.min.js`) via `jsonschema` (`4.26.0`) with **0 errors**.
- **Controlled Data Refresh & Live Model Verification (18-Dec-2026)**:
  - Created pre-refresh cache backup (`cache.abf.bak_20261217_015709_pre_refresh`), completed `Home → Refresh` in Power BI Desktop (`RefreshedTime`: `2026-12-17 19:19:04–19:19:36` UTC / `2026-12-18 00:49` IST), and saved refreshed VertiPaq cache to `cache.abf` (`41,632,783` bytes).
  - Queried the live Power BI Tabular engine via `Microsoft.PowerBI.AdomdClient.dll` (`$SYSTEM.TMSCHEMA_PARTITIONS` and `EVALUATE` DAX): confirmed all 6 imported M partitions + `dim_date` + `_Measures` in `State=1` (Ready) with `0` errors.
  - Verified live imported row counts: `fct_orders_summary` (`99,441`), `fct_order_items_detail` (`112,650`), `fact_order_payments` (`103,886`), `dim_products` (`32,951`), `dim_sellers` (`3,095`), `dim_customer_rfm` (`96,096`), and `dim_date` (`1,096`).
  - Verified all **12 baseline KPIs** on the live refreshed model and against read-only SQLite (`ecommerce.db`) and staging CSVs:
    - Total Orders: `99,441` | Merchandise GMV: `R$ 13,591,643.70` | Placed AOV: `R$ 136.68` | Delivered AOV: `R$ 137.04`
    - Total Payments: `R$ 16,008,872.12` | Delivered Orders: `96,478` | On-Time Delivery Rate: `91.89%` | Late Delivery Rate: `8.11%`
    - Customer Rating — On-Time: `4.29` (`4.2943`) | Customer Rating — Late: `2.57` (`2.5665`) | Repeat Buyers: `2,888` | Repeat Buyer GMV: `R$ 750,496.42`
- **Startup Page Correction & Final Integrity Audit (2026-12-18)**:
  - Post-save audit caught `config.activeSectionIndex = 4` (written when Power BI Desktop closed on another tab); verified via `desktop.min.js` (`_.sortBy(f.sections, e => void 0 !== e.ordinal ? e.ordinal : 0)`) that `activeSectionIndex = 0` resolves to `Section_Executive_Overview` (`1. Executive Overview`).
  - Restored `config.activeSectionIndex = 0` in `report.json` (`1`-line edit) and verified `6` pages, `71` visuals, `40` interactions, and all filters intact.
- **Refresh & Maintenance Precautions**:
  - Power BI imports exclusively from the 6 CSVs in `data/processed_pbi/` via `File.Contents(...)` (`model.bim` compatibility level `1606`, saved by Power BI Desktop `2.156.951.0`). Do **not** run `sql/00_init_database.py` or overwrite `ecommerce.db` / raw `datasets/*.csv`. Note: `dim_customer_rfm.csv[recency_days]` contains decimal strings coerced cleanly by `Int64.Type` and is unused by any DAX measure or visual.

---

## 4B. Current Verified File Manifest & SHA-256 Hashes (2026-12-18)

| Artifact | Size (bytes) | SHA-256 | Path |
|---|---:|---|---|
| PBIP Manifest | 197 | `15667C8488839A2E1B9483382078275FFA0D13A360DC501672DE10900145FEB0` | `dashboard/Olist_Ecommerce_Analytics.pbip` |
| Report Definition | 133 | `CE07E09A5446CBC082E88BA0220C94FCF787221B6A096D47BD42518F38FC4914` | `dashboard/Olist_Ecommerce_Analytics.Report/definition.pbir` |
| Report Layout (`report.json`) | 218,133 | `F889B9BC4020EA093B3FBF0CD53CBB032A4EA9A7EA2E37CF2D200E779CD11B31` | `dashboard/Olist_Ecommerce_Analytics.Report/report.json` |
| Custom Theme (`OlistModernTheme.json`) | 13,338 | `D2DB55619D778BCCF395F145A07E14136E91D167999067EEF72EFE28AC794386` | `dashboard/Olist_Ecommerce_Analytics.Report/StaticResources/RegisteredResources/OlistModernTheme.json` |
| Dataset Definition | 43 | `ED99EC078EFD2FF27FC1C65CC97902138D7D3C438ACDB7770AE37DC71C7F06C8` | `dashboard/Olist_Ecommerce_Analytics.Dataset/definition.pbism` |
| Semantic Model (`model.bim`) | 140,061 | `C80469BA2367B5037F94DA8253B77E18BF70421BCD06C4142B845E9A730DD0A4` | `dashboard/Olist_Ecommerce_Analytics.Dataset/model.bim` |
| Refreshed VertiPaq Cache (`cache.abf`) | 41,632,783 | `866111AA60A7A39D4253EE6EC826DA979BD666045F46623E5651A6D02FC7D780` | `dashboard/Olist_Ecommerce_Analytics.Dataset/.pbi/cache.abf` |
| Diagram Layout | 2,747 | `48652417BC7787B51DF8FAF08EBECBFAAB614B49DC954DA42C53578E518D0791` | `dashboard/Olist_Ecommerce_Analytics.Dataset/diagramLayout.json` |
| Power Query Scripts | 8,362 | `A0B50BABFA8515DAF396C6296257055160CDA28FF542DBF72430755BB4322698` | `dashboard/power_query_m_scripts.m` |
| Model & DAX Guide | 18,098 | `6143B054E4A5BCAAA5543A1A7F91ED1DB2EE31533171D481F389DE3F44F190B6` | `dashboard/DAX_Measures_and_Model_Guide.md` |
| SQLite Database | 194,441,216 | `601A2508BA281D330D9AC108068CA07037C7556C649A13C5121032D47B3F4869` | `ecommerce.db` |
| Analysis Notebook | 1,840,228 | `FBC65F73004763E6069EED5E689353AA2F2C9ADBAC1D05D45F71D0378F245562` | `notebooks/sales_analysis.ipynb` |

*(Staging CSV SHA-256 hashes in Section 4 Step 1 remain verified and unchanged.)*

---

## 5. Verified File Checkpoints & Backups
- **Phase 3 Redesign, Theme, Refresh & Startup Backups (2026-12-16 to 2026-12-18)**:
  - `dashboard/Olist_Ecommerce_Analytics.Report/report.json.bak_20261216_2053_p1_redesign`, `report.json.bak_20261216_224153_p1_bg`, `report.json.bak_20261216_232810_p2_redesign`, `report.json.bak_20261217_010730_p3_redesign`, `report.json.bak_20261217_011538_p4_redesign`, `report.json.bak_20261217_012117_p5_redesign`, `report.json.bak_20261217_012738_p6_redesign`, `report.json.bak_20261218_013029_startup_fix`
  - `dashboard/Olist_Ecommerce_Analytics.Report/StaticResources/RegisteredResources/OlistModernTheme.json.bak_20261218_011727_page_bg`
  - `dashboard/Olist_Ecommerce_Analytics.Dataset/.pbi/cache.abf.bak_20261217_015709_pre_refresh`
  - `PROJECT_CHECKPOINT.md.bak_20261218_013527_final_docs`, `README.md.bak_20261218_013527_final_docs`, `dashboard/PowerBI_Dashboard_User_Guide.md.bak_20261218_013527_final_docs`
- **Pre-Redesign Safety Snapshot & Backups (2026-12-16)**:
  - `dashboard_backup_pre_redesign_20261216_1935/` (Full pre-redesign `dashboard/` snapshot, 25 files hash-verified against live workspace; excludes volatile cache files `cache.abf` [41,622,803 bytes] and `cache.abf.bak_20261112_kpi_fix` [41,572,771 bytes])
  - `dashboard/Olist_Ecommerce_Analytics.Report/report.json.bak_20261216_1935_pre_redesign` (Exact pre-redesign `report.json`, SHA-256 `fe21a27ef9035a298d37afbfd39d005eca42720e9ab5099b5fd9bd43dd94203a`)
  - `PROJECT_CHECKPOINT_pre_redesign_20261216_1935.md.bak` (Pre-redesign checkpoint backup, SHA-256 `587c4e23cf1496365ce16853ae470bd885fb82557ae56260fa3eadd5cd52134f`)
  - `dashboard/PowerBI_Dashboard_User_Guide.md.bak_20261216_1935_pre_redesign` (Pre-redesign user guide backup, SHA-256 `cacc035f9561f5b9e31f44c4d4c0a07d42c05ec0a898a860f1968ce129405f2e`)
- **Remediation Phase Backups (2026-12-16)**:
  - `dashboard/Olist_Ecommerce_Analytics.Report/report.json.bak_20261216_phase1` (Pre-Phase 1 interactions fix)
  - `dashboard/Olist_Ecommerce_Analytics.Report/report.json.bak_20261216_phase2` (Pre-Phase 2 QA fixes)
  - `dashboard/Olist_Ecommerce_Analytics.Dataset/model.bim.bak_20261216_phase2` (Pre-Phase 2 `model.bim` description fix)
  - `PROJECT_CHECKPOINT_pre_phase2_20261216.md.bak` (Pre-Phase 2 checkpoint backup)
  - `dashboard/Olist_Ecommerce_Analytics.Report/report.json.bak_20261216_0243_startup`, `report.json.bak_20261216_1803_rfm`, `report.json.bak_20261216_1817_rfm_filter`, `report.json.bak_20261216_1838_p4_fix`, `report.json.bak_20261216_1923_startup`
- **Primary Database**: `G:\Ecommerce-Sales-analysis\ecommerce.db` (194,441,216 bytes, verified untouched)
- **Database Backup**: `G:\Ecommerce-Sales-analysis\ecommerce.db.bak` (194,441,216 bytes)
- **Primary Analysis Notebook**: `G:\Ecommerce-Sales-analysis\notebooks\sales_analysis.ipynb` (61 cells, 29 executed code cells, all outputs and 11 figures populated)
- **Staging Export Script**: `G:\Ecommerce-Sales-analysis\sql\export_pbi_data.py` (Validated read-only exporter)
- **Processed Staging Directory**: `G:\Ecommerce-Sales-analysis\data\processed_pbi/` (6 verified CSV tables)
- **Power BI Project Directory**: `G:\Ecommerce-Sales-analysis\dashboard/` (PBIP project, model.bim, 1600x900 6-page polished report.json, documentation)
- **KPI Fix Backups (2026-11-12)**:
  - `dashboard/Olist_Ecommerce_Analytics.Report/report.json.bak_20261112_kpi_fix` (Pre-KPI audit snapshot of report.json)
  - `dashboard/Olist_Ecommerce_Analytics.Dataset/.pbi/cache.abf.bak_20261112_kpi_fix` (Pre-KPI audit snapshot of local VertiPaq cache)
  - `PROJECT_CHECKPOINT_pre_kpi_fix_20261112.md.bak` (Checkpoint pre-KPI remediation)
- **Layout Remediation Backups**:
  - `dashboard_backup_layout_pre_polish_20261101/` (Pre-1600x900 remediation full dashboard snapshot)
  - `dashboard/Olist_Ecommerce_Analytics.Report/report.json.bak` (Exact original report.json pre-1600x900)
  - `PROJECT_CHECKPOINT_pre_remediation_20261101.md.bak` (Checkpoint pre-1600x900 remediation)
  - `dashboard_backup_layout_pre_20261030/` (Pre-layout polish snapshot of dashboard)
  - `PROJECT_CHECKPOINT_step3_layout_pre_20261030.md.bak` (Pre-layout polish checkpoint)
- **Notebook Checkpoint Backups**:
  - `notebooks/sales_analysis.ipynb.bak`
  - `notebooks/sales_analysis_step1_20261029_011741.ipynb`
  - `notebooks/sales_analysis_step2_20261029_020412.ipynb`
  - `notebooks/sales_analysis_step3_20261029_023426.ipynb`
  - `notebooks/sales_analysis_step4_20261029_025851.ipynb`
  - `notebooks/sales_analysis_step5_pre_review_20261029_032626.ipynb`
  - `notebooks/sales_analysis_step5_20261029_035152.ipynb`
  - `notebooks/sales_analysis_step6_audit_20261029_184818.ipynb`
- **Checkpoint & Readme Backups**:
  - `PROJECT_CHECKPOINT_phase1_20261029.md.bak`
  - `PROJECT_CHECKPOINT_step4_20261029.md.bak`
  - `PROJECT_CHECKPOINT_step5_pre_review_20261029_033951.md.bak`
  - `PROJECT_CHECKPOINT_step5_20261029_035152.md.bak`
  - `PROJECT_CHECKPOINT_step6_audit_20261029_184818.md.bak`
  - `PROJECT_CHECKPOINT_step1_pbi_20261029_201108.md.bak`
  - `PROJECT_CHECKPOINT_step2_pre_20261029_211500.md.bak`
  - `PROJECT_CHECKPOINT_step3_pre_20261030_021640.md.bak`
  - `dashboard_backup_step3_pre_20261030_021640/` (Pre-Step 3 dashboard snapshot)
  - `README_phase1_20261029.md.bak`

---

## 6. Final Project State & Maintenance Notes
- **Completed Deliverables**:
  1. **SQLite Pipeline (`ecommerce.db`)**: 9 raw staging tables, 5 dimensions, 3 pre-aggregated views, 2 analytical fact marts, and 6 passing validation suites (`0.00` discrepancy).
  2. **Exploratory Notebook (`notebooks/sales_analysis.ipynb`)**: 61 cells (29 executed code cells, 11 figures) covering monthly trends, delivery SLAs, customer RFM segmentation, category/seller Pareto economics, and payment/installment reconciliation.
  3. **Power BI Project (`dashboard/Olist_Ecommerce_Analytics.pbip`)**: 6 redesigned `1600 × 900` pages, 71 visuals, 45 DAX measures, 40 cross-filter interactions, `#E8EFF7` global page theme (`OlistModernTheme.json`), `activeSectionIndex = 0` startup on Page 1, and `18-Dec-2026` refreshed cache (`cache.abf`).
- **Maintenance Precautions**:
  - When reopening `dashboard/Olist_Ecommerce_Analytics.pbip` in Power BI Desktop, verify visual rendering on Page 1–6 (note that saving Power BI Desktop while on another tab updates `config.activeSectionIndex` in `report.json` to that active tab; keep `activeSectionIndex = 0` when committing/archiving).
  - Keep `ecommerce.db` and `data/processed_pbi/*.csv` untouched unless running a controlled read-only export via `sql/export_pbi_data.py`.



# Power BI Interactive Dashboard: Architecture & User Guide
**Project**: Olist Brazilian E-Commerce Analytics (2016–2018)  
**Deliverable**: `dashboard/Olist_Ecommerce_Analytics.pbip`  
**Status**: Phase 3 Complete — Redesigned (Pages 1–6), Refreshed (18-Dec-2026) & Verified  
**Target Power BI Version**: Microsoft Power BI Desktop `2.156.951.0` (64-bit)  

---

## 1. Executive Summary & Dashboard Architecture

The **Olist E-Commerce Analytics Dashboard** is built as a **Power BI Project (`.pbip`)** combining a Tabular semantic model, curated staging CSVs, a custom JSON theme, and a 6-page executive report.

### Core Architecture Highlights
* **Tabular Semantic Model (`dashboard/Olist_Ecommerce_Analytics.Dataset/model.bim`)**: Compatibility level `1606`, containing `8` user tables (`6` imported CSV tables, calculated `dim_date` covering `2016-01-01` to `2018-12-31` with `1,096` rows, and `_Measures`), `6` primary single-direction `1:N` relationships, and **45 DAX measures** across 6 display folders.
* **Curated Analytical Staging (`data/processed_pbi/*.csv`)**: All 6 imported tables are pre-cleaned and reconciled against SQLite (`ecommerce.db`, `194,441,216` bytes) with **R$ 0.00 discrepancy**.
* **Imported Tables & Post-Refresh Row Counts (Verified 18-Dec-2026)**:
  * `fct_orders_summary` (`99,441` rows — Order grain)
  * `fct_order_items_detail` (`112,650` rows — Item grain)
  * `fact_order_payments` (`103,886` rows — Payment grain)
  * `dim_products` (`32,951` rows — Product catalog, 74 English categories)
  * `dim_sellers` (`3,095` rows — Seller directory)
  * `dim_customer_rfm` (`96,096` rows — Unique customer entities)
* **Strict Grain Isolation**: Zero fact-to-fact fan-out; items and payments connect exclusively through `fct_orders_summary`.
* **Six Interactive Pages (`dashboard/Olist_Ecommerce_Analytics.Report/report.json`)**: `71` visual containers (`35` KPI cards, `6` donut charts, `6` dropdown slicers, `6` header banners, `5` clustered bar charts, `5` clustered column charts, `4` line charts, `4` tables) and **`40` explicit `visualInteractions`** protecting marketplace-level KPIs and reconciliation totals. Startup page is configured to **Page 1 — `1. Executive Overview`** (`activeSectionIndex = 0`).

---

## 2. Twelve Validated Baseline KPIs (Post-Refresh Verified 18-Dec-2026)

| Metric | Verified Value | DAX Measure & Scope (`model.bim`) |
|---|---:|---|
| **Total Orders** | **99,441** | `[Total Orders]` — `COUNTROWS('fct_orders_summary')` |
| **Merchandise GMV** | **R$ 13,591,643.70** | `[Merchandise GMV]` — `SUM('fct_order_items_detail'[item_price])` |
| **Placed AOV** | **R$ 136.68** | `[AOV Placed Orders]` — `DIVIDE([Merchandise GMV], [Total Orders])` |
| **Delivered AOV** | **R$ 137.04** | `[AOV Delivered Orders]` — `DIVIDE(CALCULATE([Merchandise GMV], order_status="delivered"), [Delivered Orders])` |
| **Total Payments** | **R$ 16,008,872.12** | `[Total Customer Payments]` — `SUM('fact_order_payments'[payment_value])` |
| **Delivered Orders** | **96,478** | `[Delivered Orders]` — `order_status = "delivered"` (`97.02%`) |
| **On-Time Delivery Rate** | **91.89%** | `[On-Time Delivery Rate]` — `88,644 / 96,470` analyzed deliveries |
| **Late Delivery Rate** | **8.11%** | `[Late Delivery Rate]` — `7,826 / 96,470` analyzed deliveries |
| **Customer Rating — On-Time** | **4.29** | `[Avg Review Score On-Time]` — delivered orders with `is_delayed = 0` (`4.2943`) |
| **Customer Rating — Late** | **2.57** | `[Avg Review Score Late]` — delivered orders with `is_delayed = 1` (`2.5665`) |
| **Repeat Buyers** | **2,888** | `[Repeat Buyers]` — `is_valid_rfm_customer = 1` and `frequency_orders > 1` (`3.04%`) |
| **Repeat Buyer GMV** | **R$ 750,496.42** | `[Repeat Buyer GMV]` — `SUM(monetary_gmv)` across 2,888 repeat buyers (`5.56%` of valid GMV) |

---

## 3. Page-by-Page Visual Catalog, Slicers, Filters & Interactions

### Page 1: Executive Overview (`1. Executive Overview` — Startup Page)
* **Objective**: Provide C-suite stakeholders with top-line marketplace KPIs, revenue trajectory, fulfillment completion, and product/payment mix.
* **Slicer**: `Filter Year` (`dim_date[Year]`, Dropdown) — slices all visuals on the page by calendar year (`2016`, `2017`, `2018`).
* **Top KPI Cards (Row 1 — 6 Cards)**: `Total Placed Orders` (`99,441`), `Delivered Orders` (`96,478`), `Merchandise GMV` (`R$ 13.59M`), `Total Customer Payments` (`R$ 16.01M`), `Placed AOV (BRL)` (`R$ 136.68`), `Delivered AOV (BRL)` (`R$ 137.04`).
* **Charts (Rows 2–3)**:
  * **Monthly Merchandise GMV Trajectory (2016–2018)** (Line Chart): Tracks GMV across `dim_date[Year Month]` (chronological ascending), highlighting Black Friday 2017 (`R$ 1.01M`).
  * **Order Fulfillment Status Mix (97.0% Delivered)** (Donut Chart): Slices `[Total Orders]` by `order_status`.
  * **Top 10 Product Categories by Merchandise GMV** (Clustered Bar Chart): Uses `FilterTop10CategoriesGMV` (`Top 10` on `dim_products[product_category_name_english]` by `[Merchandise GMV]`), led by `health_beauty`, `watches_gifts`, and `bed_bath_table`.
  * **Payment Method Value Breakdown (78.3% Credit Card, 17.9% Boleto)** (Donut Chart): Slices `[Total Customer Payments]` by `payment_type`.
* **Interaction Safeguards (`18` rules)**: Cross-filtering from Top 10 Product Categories and Payment Method Value Breakdown is disabled (`type: 3`) toward order/delivery/AOV KPIs and unrelated charts so category or payment selections do not distort marketplace-level order or AOV counts.

---

### Page 2: Sales & Monthly Trends (`2. Sales & Monthly Trends`)
* **Objective**: Examine monthly order volume scaling, fulfillment consistency, ticket stability, freight revenue, and month-by-month performance.
* **Slicer**: `Filter Year` (`dim_date[Year]`, Dropdown).
* **Top KPI Cards (Row 1 — 5 Cards)**: `Total Placed Orders` (`99,441`), `Delivered Orders (97.02%)` (`96,478`), `Total Merchandise GMV` (`R$ 13.59M`), `Total Freight Charges` (`R$ 2.25M`), `Delivered AOV (BRL)` (`R$ 137.04`).
* **Charts & Matrix (Rows 2–3)**:
  * **Monthly Orders Placed vs. Delivered Volume (2016–2018)** (Multi-Line Chart): Compares `[Total Orders]` and `[Delivered Orders]` chronologically across `dim_date[Year Month]`.
  * **Monthly Average Order Value: Placed vs. Delivered (BRL)** (Multi-Line Chart): Tracks `[AOV Placed Orders]` and `[AOV Delivered Orders]` chronologically, confirming ticket stability (`R$ 123.70`–`R$ 150.39`).
  * **Monthly Freight Charges Trajectory (BRL)** (Clustered Column Chart): Tracks `[Total Freight]` chronologically (`dim_date[Year Month]` ascending sort).
  * **Monthly Operational Performance Matrix** (Table): Displays `Year Month`, `Total Orders`, `Delivered Orders`, `Merchandise GMV`, `Total Freight`, and `AOV Delivered Orders`.

---

### Page 3: Delivery & Customer Reviews (`3. Delivery & Customer Reviews`)
* **Objective**: Measure delivery SLA compliance, monthly SLA trajectory, geographic transit disparities, and customer review score impact from delays.
* **Slicer**: `Filter State` (`fct_orders_summary[customer_state]`, Dropdown).
* **Top KPI Cards (Row 1 — 6 Cards)**: `Analyzed Deliveries` (`96,470`; excludes `8` delivered orders with blank `order_delivered_customer_date`), `On-Time Deliveries` (`88,644`), `Late Deliveries` (`7,826`), `On-Time SLA Rate` (`91.89%`), `On-Time Review Score` (`4.29`), `Late Review Score` (`2.57`).
* **Charts (Rows 2–3)**:
  * **SLA Compliance Split (0 = On-Time 91.89%, 1 = Late 8.11%)** (Donut Chart): Slices `[Analyzed Deliveries]` by `is_delayed`.
  * **Customer Rating Impact: On-Time (4.29) vs. Late (2.57) Stars** (Clustered Column Chart): Uses `FilterNotBlankIsDelayed` (`is_delayed IS NOT NULL`) to exclude undelivered orders without an SLA flag, displaying `-1.72` star rating drop on late deliveries.
  * **Monthly On-Time Delivery Rate Trajectory (2016–2018)** (Line Chart): Chronological `[On-Time Delivery Rate]`, spotlighting Nov 2017 Black Friday (`85.7%`) and Mar 2018 Correios disruption (`78.6%`).
  * **Average Actual Delivery Transit Days by Destination State** (Clustered Bar Chart): Contrasts Southeast states (e.g., SP) against longer-transit North/Northeast states.

---

### Page 4: Customer RFM Segmentation (`4. Customer RFM Segmentation`)
* **Objective**: Analyze customer acquisition vs. retention (`96.96%` one-time vs. `3.04%` repeat buyers) and RFM strategic segment economics.
* **Slicer**: `Filter Segment` (`dim_customer_rfm[customer_segment]`, Dropdown).
* **Top KPI Cards (Row 1 — 6 Cards)**: `Total Customer Entities` (`96,096`), `Valid RFM Customers` (`94,990`), `One-Time Buyers (96.96%)` (`92,102`), `Repeat Buyers (3.04%)` (`2,888`), `Repeat Buyer GMV` (`R$ 750,496.42`), `Repeat GMV Share (5.56%)` (`5.56%`).
* **Charts & Table (Rows 2–3)**:
  * **Customer Count by Strategic RFM Segment** (Clustered Bar Chart): Displays valid customer counts across the 6 valid RFM segments (`Standard One-Time`: `35,075`, `Promising Recent`: `23,271`, `At-Risk High-Value`: `22,432`, `Recent High-Value`: `11,324`, `Loyal Repeat Buyers`: `1,548`, `Champions`: `1,340`).
  * **GMV Contribution by RFM Segment (At-Risk 39%, Champions 3%)** (Donut Chart): Uses `[Valid Order GMV]` (`R$ 13,494,400.74`) and `FilterExcludeCanceledUnavailableRFM` to exclude `Excluded (Canceled/Unavailable Only)` (`1,106` entities with `0` valid orders).
  * **Order Frequency Distribution (97.0% One-Time Buyers)** (Clustered Column Chart): Customer counts by `frequency_orders`.
  * **RFM Segment Strategic Economics & Ticket Profiles** (Table): Uses `FilterExcludeCanceledUnavailableRFM` to display only the 6 valid segments with `Valid RFM Customers`, `Valid Order GMV`, `Valid Orders`, and `AOV Valid Orders`.

---

### Page 5: Product Categories & Sellers (`5. Product Categories & Sellers`)
* **Objective**: Evaluate product category revenue, freight friction, merchant state concentration, and top seller accounts.
* **Slicer**: `Filter Seller State` (`dim_sellers[seller_state]`, Dropdown).
* **Top KPI Cards (Row 1 — 6 Cards)**: `Total Order Items` (`112,650`), `Merchandise GMV` (`R$ 13.59M`), `Total Freight Charges` (`R$ 2.25M`), plus 3 marketplace-level cards: `Delivered AOV (Marketplace)` (`R$ 137.04`), `Delivered Orders (Marketplace)` (`96,478`), `Total Placed Orders (Marketplace)` (`99,441`).
* **Charts & Table (Rows 2–3)**:
  * **Top 10 Product Categories by Merchandise GMV** (Clustered Bar Chart): Uses `FilterTop10CategoriesGMV` (`Top 10` categories by `[Merchandise GMV]`).
  * **Category Freight Burden by Product Category (BRL)** (Clustered Bar Chart): Ranks categories by `[Total Freight]`.
  * **Seller Fulfillment Volume by Merchant State (SP Dominance)** (Clustered Column Chart): Ranks `[Merchandise GMV]` by `dim_sellers[seller_state]`.
  * **Top Merchant Accounts Performance & Contribution** (Table): Lists `seller_id`, `seller_city`, `seller_state`, `Total Items`, `Merchandise GMV`, and `Total Freight`.
* **Interaction Safeguards (`15` rules)**: `Filter Seller State` and all charts/table on Page 5 have cross-filtering disabled (`type: 3`) toward the 3 `(Marketplace)` KPI cards so seller-level filtering never distorts marketplace order totals or Delivered AOV.

---

### Page 6: Payments & Installments (`6. Payments & Installments`)
* **Objective**: Detail payment method mix, multi-payment order combinations, credit card installment schedules (*parcelamento*), and full financial reconciliation.
* **Slicer**: `Filter Payment` (`fact_order_payments[payment_type]`, Dropdown).
* **Top KPI Cards (Row 1 — 6 Cards)**: `Total Payments (R$ 16.01M)`, `Credit Card (R$ 12.54M)`, `Boleto (R$ 2.87M)`, `Vouchers (R$ 379.4k)`, `Debit Card (R$ 218.0k)`, `Multi-Installment CC` (`R$ 10.10M` / `R$ 10,101,450.13`).
* **Charts & Table (Rows 2–3)**:
  * **Payment Method Value Mix (BRL R$)** (Donut Chart): Slices `[Total Customer Payments]` by `payment_type`.
  * **Order Payment Method Combinations (Single vs. Split)** (Donut Chart): Slices `[Total Orders]` by `payment_types_list` (`97.02%` single-payment vs. `2.98%` split-payment).
  * **Credit Card Installment Distribution (Spikes at 1x, 3x, 6x, 8x, 10x)** (Clustered Column Chart): Uses `FilterCreditCardOnly` (`payment_type = 'credit_card'`, `76,795` credit card rows: `25,455` 1x, `51,338` 2x–24x, and `2` 0x anomalous rows).
  * **Marketplace Financial Reconciliation Matrix (R$ 0.00 Discrepancy)** (Table): 7-column summary (`Payments`: `R$ 16,008,872.12`, `Items Gross`: `R$ 15,843,553.24`, `Comp 1: Unfulfilled`: `+R$ 162,591.95`, `Comp 2: Net Residual`: `+R$ 2,870.39`, `Comp 3: No Payment`: `-R$ 143.46`, `Explained Var.`: `+R$ 165,318.88`, `Unexplained Var.`: `R$ 0.00`) with concise aliases and totals row disabled (`no total` row).
* **Interaction Safeguards (`7` rules)**: `Filter Payment` and the payment charts have cross-filtering disabled (`type: 3`) toward the Reconciliation Matrix and Order Payment Combinations Donut so selecting e.g. `credit_card` preserves the `R$ 0.00` Unexplained Variance reconciliation view.

---

## 4. How to Open & Safely Refresh in Power BI Desktop

1. **Open the Project**:
   * Launch Microsoft Power BI Desktop (`2.156.951.0` or compatible).
   * Click `File` → `Open report` → select `G:\Ecommerce-Sales-analysis\dashboard\Olist_Ecommerce_Analytics.pbip`.
   * The report opens on **Page 1 — `1. Executive Overview`** (`activeSectionIndex = 0`).
2. **Safe Data Refresh Procedure & Precautions**:
   * All 6 Power Query M tables import **exclusively** from local CSV files in `G:\Ecommerce-Sales-analysis\data\processed_pbi\`.
   * Power BI Desktop does **not** connect directly to `ecommerce.db` or `datasets/*.csv`.
   * **Do not run `sql/00_init_database.py`** and do not reingest or overwrite `ecommerce.db` or raw `datasets/*.csv`.
   * To refresh from the staging CSVs, click **Home → Refresh** in Power BI Desktop (if prompted for a Privacy Level on local files, choose *Organizational* or *Public*).
   * *Save precaution*: Power BI Desktop writes `config.activeSectionIndex` in `report.json` based on the currently open tab when saving. Return to **Page 1 (`1. Executive Overview`)** before saving if you want future openings to start on Page 1.

---

## 5. Layout Geometry, Typography & Visual Design System

* **Global Theme (`OlistModernTheme.json`)**:
  * **Page Canvas Background**: Soft blue-grey `#E8EFF7` (`visualStyles.page["*"].background`).
  * **Outspace**: `#EAF0F6` (`visualStyles.page["*"].outspace`).
* **Canvas & Grid (`1600 × 900` px)**:
  * Outer margins: `24 px` left/right (`x=24..1576`), `14 px` top (`y=14`), `24 px` bottom (`y<=876`).
  * Row 0 (`y=14, h=54`): `1310 px` header banner + `222 px` dropdown slicer (`20 px` gap).
  * Row 1 (`y=84, h=96`): 6 KPI cards (`245–246 px` wide) or 5 KPI cards on Page 2 (`297–300 px` wide).
  * Row 2 (`y=196, h=330`): Primary analytical charts.
  * Row 3 (`y=542, h=334`): Secondary distribution charts and matrix tables (`580–952 px` wide).
* **Visual Surfaces & Typography**:
  * **KPI Cards**: Coordinated pastel blue (`#EDF4FF` / `#E9F4FE`), teal (`#E7F7F5` / `#E8F8F3`), lavender (`#F0EEFF` / `#F4F0FF`), and orange (`#FFF4EC`) fills with matching `1 px` borders (`8 px` radius), `21 pt` `Segoe UI Semibold` navy (`#0F172A`) callouts, and `10 pt` `Segoe UI Semibold` slate (`#334155`) titles.
  * **Charts, Tables, Banners & Slicers**: Crisp white `#FFFFFF` surfaces with `#DCE5F0` `1 px` borders (`#CBD5E1` on slicers), `8 px` border radius, `11.5 pt` `Segoe UI Semibold` `#0F172A` titles, and `#334155` / `#1E293B` axes, legends, and table text (`dotted` `#E2E8F0` gridlines).

---

## 6. Known Analytical Boundaries & Caveats

* The underlying 2016–2018 Olist dataset contains no COGS/wholesale cost, ad spend/CAC, warehouse inventory, web traffic/session funnel, dedicated refund ledger, voucher issuance source, financing interest-rate split (*sem juros* vs. interest-bearing), or Pix transactions (launched in late 2020).
* In `dim_customer_rfm.csv`, `recency_days` exports decimal values rounded cleanly via Power Query `Int64.Type`; no DAX measure or report visual references `recency_days`.

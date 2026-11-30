# E-Commerce Sales & Supply Chain Analytics

**SWYNEX Technologies | Data Analyst Internship | Task 4 — Final Data Analytics Project**

An end-to-end case study integrating MySQL data preparation, SQL and Excel exploratory analysis, and interactive Power BI reporting on the DataCo Smart Supply Chain dataset.

[Final case study (PDF)](04_Final_Project_Report/Final_Project_Report.pdf) · [Dashboard preview (PDF)](03_Power_BI_Dashboard/Dashboard_Preview.pdf) · [Aggregate Excel analysis](02_Exploratory_Data_Analysis/EDA_Aggregates.xlsx) · [DAX reference](03_Power_BI_Dashboard/DAX_Measures.txt)

## 1. Business problem and objectives

A global e-commerce operation needs to understand recorded sales, profitability, customer purchasing patterns and delivery reliability. The case study identifies where performance is strong, where losses or delays occur, and which business questions merit further investigation. It is an analysis of a historical dataset, not a claim of an implemented improvement at a real company.

- Measure recorded sales, profit, order volume and trends.
- Identify leading products, categories, markets and loss-making products.
- Evaluate customer segments and repeat purchasing.
- Investigate shipping delays, delivery status and regional performance.
- Deliver a reusable, interactive reporting model and decision-oriented recommendations.

## 2. Dataset

| Characteristic | Value |
|---|---:|
| Order-item rows | 180,519 |
| Original source columns | 53 |
| Distinct orders | 65,752 |
| Distinct customers | 20,652 |
| Products | 118 |
| Order countries and territories | 164 |
| Order date range | 2015-01-01 to 2018-01-31 |
| Grain | One row per order item |

**Source:** Fabian Constante, Fernando Silva and António Pereira, *DataCo Smart Supply Chain for Big Data Analysis*, Mendeley Data, version 5. [Original dataset and licence terms](https://data.mendeley.com/datasets/8gx2fvg2k6/5) · [Kaggle mirror](https://www.kaggle.com/datasets/shashwatwork/dataco-smart-supply-chain-for-big-data-analysis) · [Data dictionary](01_Data_Cleaning/DescriptionDataCoSupplyChain.csv).

**Tools:** MySQL 8.0, MySQL Workbench, Excel, Power Query (M), Power Pivot, Power BI Desktop, DAX and GitHub.

## 3. End-to-end workflow

```mermaid
flowchart LR
  A[DataCo CSV] --> B[MySQL typed import]
  B --> C[Cleaning and validation]
  C --> D[SQL EDA]
  C --> E[Excel PivotTables]
  C --> F[Power Query and star schema]
  F --> G[DAX and Power BI report]
  D --> H[Reconciliation and business insights]
  E --> H
  G --> H
  H --> I[Recommendations and case study]
```

## 4. Task 1 — Data cleaning and preparation

The [cleaning script](01_Data_Cleaning/SQL_Data_Cleaning.sql) creates `dataco_analytics.supply_chain` with 53 appropriately typed fields, loads the CSV with `LOAD DATA LOCAL INFILE`, converts dates, standardizes blank values to NULL, validates the order-item key and uses a 164-entry mapping table to standardize order-country names. Country matching uses binary casts. Original monetary amounts and negative profit values are retained.

| Quality check | Recorded result |
|---|---:|
| Rows before / after | 180,519 / 180,519 |
| Columns before / after | 53 / 53 |
| Duplicate or null order-item IDs | 0 |
| Missing order / shipping dates | 0 / 0 |
| Business-rule violations checked | 0 |
| Gross sales mismatches (0.01 tolerance) | 0 |
| Net sales / discount / profit mismatches (adjusted tolerance) | 0 / 0 / 0 |

| Missing field | Count | Treatment |
|---|---:|---|
| product_description | 180,519 | NULL; no fabricated descriptions |
| order_zipcode | 155,679 | NULL |
| customer_lname | 8 | NULL |
| customer_zipcode | 3 | NULL |

The final tolerances are 0.011 for net sales, `sales * 0.005 + 0.011` for discount and `order_item_total * 0.005 + 0.011` for profit. These accommodate rounded source ratios; passing the checks does not prove the underlying accounting definitions. Original SQL data is preserved, while unnecessary fields are excluded from the reporting model during preparation. [Phase documentation](01_Data_Cleaning/README.md).

## 5. Task 2 — Exploratory data analysis

The [21-query SQL script](02_Exploratory_Data_Analysis/SQL_Exploratory_Data_Analysis.sql) uses grouped aggregations, distinct counts, date functions, CASE expressions, HAVING, NULLIF and a CTE. Excel PivotTables and DAX were used to cross-check and visualize the results. The new [aggregate-only workbook](02_Exploratory_Data_Analysis/EDA_Aggregates.xlsx) contains saved summary values from the original Excel workbook; it is not the original customer-level Data Model.

| Query group | Business questions |
|---|---|
| 01–03 | Overall KPIs, margin, average order value, descriptive statistics |
| 04–07 | Annual/monthly sales, peak months, order status |
| 08–13 | Discount, loss-making items, leading products, profitable/loss-making products, categories |
| 14–16 | Segments, high-spending customers, repeat customers |
| 17–18 | Countries and markets |
| 19–21 | Delivery outcomes, shipping modes and regions |

### Executive KPI summary

| Metric | Recorded result |
|---|---:|
| Gross sales | 36,784,735.01 |
| Net sales | 33,054,402.38 |
| Total profit | 3,966,902.97 |
| Total discount | 3,730,378.40 |
| Profit margin | 12.00% |
| Average order value | 502.71 |
| Total quantity | 384,079 |
| Repeat customers | 11,768 (56.98%) |
| One-time customers | 8,884 (43.02%) |
| Late orders | 36,048 (54.82%) |
| Canceled shipments | 2,855 (4.34%) |
| Average actual / scheduled shipping | 3.50 / 2.93 days |
| Average shipping delay | 0.57 days |

Financial values are expressed in source units; currency has not been independently confirmed. Sales and profit include all recorded order statuses, not necessarily realized revenue.

### Six EDA visualizations

#### 1. Annual sales and profit

![Annual sales and profit](02_Exploratory_Data_Analysis/Charts/01_Annual_Sales.png)

**Insight:** Net sales fell by 4.03% in 2017 versus 2016, despite more orders. Compare complete years only.

#### 2. Monthly net sales trend

![Monthly net sales trend](02_Exploratory_Data_Analysis/Charts/02_Monthly_Trend.png)

**Insight:** September 2017 was the highest recorded month (1.03M). The drop from November 2017 warrants a data-coverage and demand review.

#### 3. Profit margin by discount group

![Profit margin by discount group](02_Exploratory_Data_Analysis/Charts/03_Discount_Margin.png)

**Insight:** Margin ranged from 13.09% without discounts to 11.65% above 20%; this is an association, not causation.

#### 4. Customer segment contribution

![Customer segment contribution](02_Exploratory_Data_Analysis/Charts/04_Customer_Segments.png)

**Insight:** Consumer contributed 51.93% of recorded net sales; Corporate had the highest segment average order value (505.17).

#### 5. International market performance

![International market performance](02_Exploratory_Data_Analysis/Charts/05_Market_Performance.png)

**Insight:** Europe led market sales (9.77M) and profit (1.17M); USCA had the highest margin (12.39%).

#### 6. Shipping mode performance

![Shipping mode performance](02_Exploratory_Data_Analysis/Charts/06_Shipping_Performance.png)

**Insight:** First Class had a 95.27% late order rate versus 38.13% for Standard Class. Standard Class had the largest late-order count (14,995).

[Detailed Task 2 documentation](02_Exploratory_Data_Analysis/README.md).

## 6. Task 3 — Interactive Power BI report

Power Query prepares a central order-item fact table and five dimensions, using active single-direction one-to-many relationships. The calendar contains 1,461 dates across 2015–2018, with months sorted by month number. A dedicated `Measure` table and disconnected `Customer_Type` table support reporting. The DAX reference documents 37 measures and two discount-group calculated columns.

```mermaid
erDiagram
    Dim_Date ||--o{ Fact_Supply_Chain : order_date_key
    Dim_Product ||--o{ Fact_Supply_Chain : product_card_id
    Dim_Customer ||--o{ Fact_Supply_Chain : customer_id
    Dim_Geography ||--o{ Fact_Supply_Chain : geography_key
    Dim_Shipping ||--o{ Fact_Supply_Chain : shipping_mode
```

| Dimension | Key | Members recorded during development |
|---|---|---:|
| Date | Date | 1,461 |
| Product | product_card_id | 118 |
| Customer | customer_id | 20,652 |
| Geography | geography_key | 3,772 |
| Shipping | shipping_mode | 4 |

The report has four 1600 × 900 pages, 24 KPI indicators, 16 charts, 20 slicers and four page navigators. Sales/customer pages use Year, Month, Market, Category and Customer Segment. The logistics page uses Year, Month, Market, Region and Shipping Mode. Slicers and navigation were tested by the report author; the PDF and PNGs are static exports.

### Executive Overview

![Executive Overview](03_Power_BI_Dashboard/Dashboard_Images/01_Executive_Overview.png)

Monitor net sales, profit, margin, orders, customers and average order value with monthly trends, segment/market sales and delivery performance.

### Sales & Product Analysis

![Sales & Product Analysis](03_Power_BI_Dashboard/Dashboard_Images/02_Sales_Product_Analysis.png)

Compare leading products/categories, discount profitability and three loss-making products.

### Customer & Market Analysis

![Customer & Market Analysis](03_Power_BI_Dashboard/Dashboard_Images/03_Customer_Market_Analysis.png)

Explore repeat/one-time purchasing, segment sales and profit, country rankings and market margins.

### Supply Chain Analysis

![Supply Chain Analysis](03_Power_BI_Dashboard/Dashboard_Images/04_Supply_Chain_Analysis.png)

Review delivery outcomes, shipping-mode and regional delay rates, and actual versus scheduled shipping days.

[Detailed Task 3 documentation](03_Power_BI_Dashboard/README.md) · [DAX formulas](03_Power_BI_Dashboard/DAX_Measures.txt).

## 7. Business recommendations

| Priority | Evidence | Proposed next action | Measure to monitor |
|---|---|---|---|
| High — fulfillment | 36,048 late orders; First Class 95.27% late | Investigate promise windows and fulfillment bottlenecks; prioritize both rate and order volume | Late rate and late order count by mode |
| High — profitability | 13.09% no-discount margin vs 11.65% above 20% | Test promotion economics by product and segment, controlling for mix | Contribution margin and net sales |
| Medium — customer | 56.98% historical repeat-purchase rate | Segment repeat and one-time customers; test retention campaigns using comparable time windows | Repeat-purchase rate and margin |
| Medium — markets | Europe leads sales; USCA leads margin | Review market cost structure and product mix before reallocating resources | Market net sales and profit margin |
| Medium — sales trend | 2017 net sales down 4.03%; late-2017 decline | Confirm coverage and status mix; investigate AOV and demand | Like-for-like sales and AOV |
| Medium — product losses | Three products have negative aggregate profit | Review cost allocation, returns and promotions before assortment decisions | Product-level profit and margin |

No future improvement or causal effect is claimed; these are hypotheses and actions for business review.

## 8. Reproduce the project

1. Download the credited source dataset; review its licence and data-handling obligations.
2. Open `01_Data_Cleaning/SQL_Data_Cleaning.sql` in MySQL Workbench. Replace the example CSV path, confirm file encoding/line endings and enable local import only for a trusted file and server. Run once in a fresh database, checking warnings and mapping coverage.
3. Run `02_Exploratory_Data_Analysis/SQL_Exploratory_Data_Analysis.sql` against `dataco_analytics.supply_chain` and reconcile the outputs with the aggregate workbook and charts.
4. In Power BI Desktop import the cleaned table, build the dimensions and keys as described, mark the date table, create the relationships and apply the DAX reference.
5. Recreate or privately open the interactive PBIX, verify all measures and test the slicers and navigation. Compare unfiltered values with the supplied dashboard PDF.

## 9. Validation, limitations and responsible sharing

- The original dataset and live MySQL database were not included in this final ZIP; SQL results are from the phase documentation and saved outputs, not a fresh execution.
- The original Excel workbook contains an embedded data model; the PBIX has a compressed semantic model. Both passed archive integrity checks, but the embedded data and every DAX expression could not be fully independently audited or executed here.
- The final public package contains aggregate images, a new aggregate-only XLSX, SQL, DAX documentation and PDFs. The original PBIX and Excel files are retained separately by the author for authorized review. If the portal explicitly requires the PBIX, arrange reviewer access or share a privacy-reviewed version; the aggregate workbook is not an interactive Power BI substitute.
- January 2018 is partial-year data; use comparable periods. The calendar extends through December 2018 for time intelligence, not because transactions exist in every month.
- All recorded order statuses are included in financial totals; delivery rates use all recorded orders (including cancellations). Order-level shipping consistency was checked during development; average shipping delay includes all recorded orders, not only late ones.
- Repeat customers are customers with more than one distinct order in the selected filter context, not a cohort retention measure.
- The disconnected customer-type chart does not directly filter fact rows. Delivery status measures may override direct status filters; test these interactions before using filtered KPIs operationally.
- Missing fields and source spelling anomalies are not fabricated. Discount and profitability patterns are observational, not causal.

## 10. Repository structure

```text
SWYNEX-Final-Data-Analytics-Project/
├── README.md
├── 01_Data_Cleaning/
│   ├── SQL_Data_Cleaning.sql
│   ├── DescriptionDataCoSupplyChain.csv
│   └── README.md
├── 02_Exploratory_Data_Analysis/
│   ├── SQL_Exploratory_Data_Analysis.sql
│   ├── EDA_Aggregates.xlsx
│   ├── Charts/ (6 images)
│   └── README.md
├── 03_Power_BI_Dashboard/
│   ├── DAX_Measures.txt
│   ├── Dashboard_Preview.pdf
│   ├── Dashboard_Images/ (4 images)
│   └── README.md
└── 04_Final_Project_Report/
    └── Final_Project_Report.pdf
```

## Conclusion

The final case study integrates typed SQL ingestion, documented quality checks, 21 business queries, six EDA visuals, a star schema and four interactive Power BI pages. It illustrates how a historical transactional dataset can support business decision-making while retaining clear metric definitions and analytical limitations.

**Previous phase repositories:** [Task 1](https://github.com/shaiksubhahanvali/E-Commerce-Sales-Supply-Chain-Analysis) · [Task 2](https://github.com/shaiksubhahanvali/SWYNEX-Exploratory-Data-Analysis) · [Task 3](https://github.com/shaiksubhahanvali/SWYNEX-Interactive-Dashboard).

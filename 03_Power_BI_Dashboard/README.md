> Archived phase documentation; see the [final case study](../README.md) for current project status and the final repository layout.

# E-Commerce & Supply Chain Analytics

**SWYNEX Technologies | Data Analyst Internship | Task 3 – Interactive Dashboard**

A four-page Power BI report built on the cleaned DataCo Smart Supply Chain dataset. The report translates the SQL and Excel exploratory analysis from Tasks 1 and 2 into interactive business insights covering sales, products, customers, markets and logistics.

[View the complete four-page dashboard PDF](Dashboard_Preview.pdf) · [DAX calculation reference](DAX_Measures.txt)

## Business objectives

- Monitor recorded sales, profitability, order volume and customer activity.
- Identify high-performing products, categories and markets, as well as loss-making products.
- Explore purchasing frequency and customer segment performance.
- Evaluate delivery delays, shipping modes and regional logistics performance.
- Enable users to explore the results through slicers, chart interactions and page navigation.

## Dataset and tools

| Dataset characteristic | Value |
|---|---:|
| Order-item records | 180,519 |
| Columns in original cleaned source | 53 |
| Distinct orders | 65,752 |
| Distinct customers | 20,652 |
| Distinct products | 118 |
| Order countries and territories | 164 |
| Order date range | January 2015 – January 2018 |

**Tools:** MySQL, Power BI Desktop, Power Query (M), DAX, Microsoft Excel and GitHub.

**Dataset attribution:** [DataCo Smart Supply Chain, original Mendeley Data publication](https://data.mendeley.com/datasets/8gx2fvg2k6/5) · [Kaggle dataset](https://www.kaggle.com/datasets/shashwatwork/dataco-smart-supply-chain-for-big-data-analysis). The dataset is credited to its original creators; this project contains transformed analysis and visualizations.

**Previous work:** [Task 1 – Data Cleaning & Preparation](https://github.com/shaiksubhahanvali/E-Commerce-Sales-Supply-Chain-Analysis) · [Task 2 – Exploratory Data Analysis](https://github.com/shaiksubhahanvali/SWYNEX-Exploratory-Data-Analysis).

## Development workflow

```mermaid
flowchart LR
    A[Cleaned MySQL data] --> B[Power Query]
    B --> C[Star schema]
    C --> D[DAX measures]
    D --> E[Four report pages]
    E --> F[Filters and navigation]
    F --> G[SQL reconciliation and testing]
```

## Data model

The central fact table is at order-item grain. Five dimensions filter it through active one-to-many, single-direction relationships. A dedicated `Measure` table organizes calculations, and a disconnected `Customer_Type` table supports the repeat/one-time customer visualization.

```mermaid
erDiagram
    Dim_Date ||--o{ Fact_Supply_Chain : order_date_key
    Dim_Product ||--o{ Fact_Supply_Chain : product_card_id
    Dim_Customer ||--o{ Fact_Supply_Chain : customer_id
    Dim_Geography ||--o{ Fact_Supply_Chain : geography_key
    Dim_Shipping ||--o{ Fact_Supply_Chain : shipping_mode
```

| Dimension | Key | Validated members during development |
|---|---|---:|
| Dim_Date | Date | 1,461 |
| Dim_Product | product_card_id | 118 |
| Dim_Customer | customer_id | 20,652 |
| Dim_Geography | geography_key | 3,772 |
| Dim_Shipping | shipping_mode | 4 |

The calendar spans complete years 2015–2018. Month names are sorted using month number. The active relationship uses order dates, not shipment dates. The diagram above documents the relationship design rather than reproducing a Model View screenshot.

## Executive KPI summary

| Metric | All-data result |
|---|---:|
| Gross sales | 36,784,735.01 |
| Net sales | 33,054,402.38 |
| Total profit | 3,966,902.97 |
| Profit margin | 12.00% |
| Total orders | 65,752 |
| Total customers | 20,652 |
| Average order value | 502.71 |
| Repeat customer rate | 56.98% |
| Late orders | 36,048 |
| Late order rate | 54.82% |
| Average shipping delay | 0.57 days |

The PDF displays rounded KPIs; precise financial values are from the preceding SQL analysis. Monetary values are expressed in source units because the currency has not been confirmed. These are recorded sales and profit across all order statuses, not necessarily realized revenue.

## Interactive report pages

### 1. Executive Overview

![Executive Overview](Dashboard_Images/01_Executive_Overview.png)

**Purpose:** Monitor six executive KPIs, monthly sales, customer segment contribution, market sales and delivery performance.

**Findings:** Recorded net sales reached 33.05M with a 12.00% profit margin. September 2017 was the highest-selling month in the prior SQL analysis (1.03M). Europe led market sales (9.77M), and the Consumer segment contributed 51.93%. The decline from November 2017 warrants investigation into sales activity and data coverage.

### 2. Sales & Product Analysis

![Sales and Product Analysis](Dashboard_Images/02_Sales_Product_Analysis.png)

**Purpose:** Identify leading products and categories, profitability patterns, discount performance and loss-making products.

**Findings:** 118 products were recorded, including three with negative aggregate profit. Profit margin ranged from 13.09% without discounts to 11.65% above 20% discounts. The SOLE E35 Elliptical recorded the largest aggregate loss among the three loss-making products (-965.12).

**Recommendation:** Examine discount policy, costs and product mix before adjusting prices or assortment. The discount-margin relationship is observational and does not establish causation.

### 3. Customer & Market Analysis

![Customer and Market Analysis](Dashboard_Images/03_Customer_Market_Analysis.png)

**Purpose:** Explore repeat purchases, customer segment performance, top countries by net sales and market profit margins.

**Findings:** 11,768 customers placed more than one distinct order (56.98%); 8,884 placed one order (43.02%). The United States led order-country sales (4.39M), while USCA had the highest market profit margin (12.39%). Europe had the highest recorded market sales but not the highest margin.

**Recommendation:** Investigate retention opportunities and compare market growth opportunities against profitability. Repeat-customer classification is recalculated in the selected filter context and is not a cohort retention measure.

### 4. Supply Chain Analysis

![Supply Chain Analysis](Dashboard_Images/04_Supply_Chain_Analysis.png)

**Purpose:** Monitor delivery outcomes, shipping mode delays, regional delivery performance and actual versus scheduled shipping days.

**Findings:** 36,048 orders were late (54.82%), 15,127 were early, 11,722 were on time, and 2,855 shipments were canceled. First Class had a 95.27% late order rate versus 38.13% for Standard Class. Central Africa had the highest displayed regional late rate (57.55%). Average actual shipping days were 3.50 versus 2.93 scheduled days, a difference of 0.57 days.

**Recommendation:** Investigate the feasibility of promised delivery times, fulfillment capacity and regional logistics. Assess late-order counts as well as rates when prioritizing regions.

## Report interactivity

| Feature | Implementation |
|---|---|
| Page navigation | Four report pages with page navigation buttons |
| Sales and customer slicers | Year, Month, Market, Category, Customer Segment |
| Logistics slicers | Year, Month, Market, Region, Shipping Mode |
| Dynamic KPIs | DAX measures evaluated in filter context |
| Visual interactions | Cross-filtering between compatible report visuals |
| Top-N analysis | Product, category, country and regional rankings |
| Customer behaviour | Disconnected category table and measure-based counts |

The report author tested the slicers, chart responses and navigation in Power BI Desktop. The attached PDF and PNGs are static exports and do not reproduce those interactions.

## Validation and analytical limitations

- Unfiltered KPI values were reconciled against Task 2 SQL output at the displayed precision.
- Order counts use distinct order IDs; transaction rows represent order items, not orders.
- A shipping consistency check returned zero orders with conflicting delivery statuses or actual/scheduled shipping-day values during development.
- All delivery rates use all recorded orders as the denominator, including canceled shipments. Average shipping delay also includes all recorded orders and is not restricted to late orders.
- January 2018 is partial-year data. Do not compare it with the whole of 2017 as an annual growth rate; use like-for-like monthly periods.
- DAX documentation records the development formulas. It is not an independently extracted or executed copy of the compressed PBIX semantic model.
- The disconnected customer-type chart responds to slicers through its measures; selecting its slices does not automatically filter the fact table. Delivery-status-specific measures may override a direct status selection; validate visual interactions before relying on these selections.

## Repository structure

```text
SWYNEX-Interactive-Dashboard/
├── README.md
├── DAX_Measures.txt
├── Dashboard_Preview.pdf
└── Dashboard_Images/
    ├── 01_Executive_Overview.png
    ├── 02_Sales_Product_Analysis.png
    ├── 03_Customer_Market_Analysis.png
    └── 04_Supply_Chain_Analysis.png
```

## Reproducing the report

1. Obtain the credited source dataset and follow the Task 1 MySQL cleaning procedure.
2. Import the cleaned `supply_chain` table into Power BI Desktop and prepare the fact/dimension queries, date keys and geographical key.
3. Create and validate the relationships described above, mark the calendar as a date table, and configure month sorting.
4. Recreate measures and calculated columns from the DAX reference, then build the visuals and slicers shown in the preview.
5. Reconcile the resulting KPIs against the Task 2 SQL queries and test navigation and filter interactions.

The public package intentionally contains aggregate outputs rather than the imported PBIX or full customer-level dataset. A private PBIX can be supplied to an authorized reviewer after checking the embedded data, or a reviewed data-free Power BI template can be shared separately.

## Conclusion

This report connects data preparation, SQL analysis, dimensional modeling and DAX calculations to four interactive analytical views. It highlights business performance and identifies specific profitability, customer and logistics questions for further investigation.

> Archived phase documentation; see the [final case study](../README.md) for current project status and the final repository layout.

# E-Commerce Sales & Supply Chain Analysis

**SWYNEX Technologies | Data Analyst Internship | Task 2 – Exploratory Data Analysis**

## Project overview

This project builds on the cleaned DataCo Smart Supply Chain dataset prepared in Task 1. It uses MySQL to investigate 21 business questions and Microsoft Excel to visualize six major findings using PivotTables, charts, Power Query and Data Model measures. The objective is to understand recorded sales, profitability, customer behavior, international markets and delivery performance, and identify opportunities for further investigation before interactive dashboard development.

## Dataset and tools

| Dataset characteristic | Value |
|---|---:|
| Order-item records | 180,519 |
| Columns in private cleaned dataset | 53 |
| Unique orders | 65,752 |
| Unique customers | 20,652 |
| Unique products | 118 |
| Order countries and territories | 164 |
| Order date range | Jan 2015 – Jan 2018 |

**Tools:** MySQL 8.0, MySQL Workbench, Microsoft Excel, Power Query, Power Pivot / DAX, GitHub.

**Source:** [DataCo Smart Supply Chain – original dataset](https://data.mendeley.com/datasets/8gx2fvg2k6/5) · [Kaggle dataset](https://www.kaggle.com/datasets/shashwatwork/dataco-smart-supply-chain-for-big-data-analysis) · [Task 1 cleaning repository](https://github.com/shaiksubhahanvali/E-Commerce-Sales-Supply-Chain-Analysis).

The full raw and cleaned datasets and the original Excel workbook are kept privately because they contain customer-level information. This repository contains aggregate chart images and SQL code, not the embedded customer Data Model. Authorized reviewers may request access to the private files.

## Analysis workflow

```mermaid
flowchart LR
    A[Task 1 cleaned dataset] --> B[MySQL: 21 business queries]
    A --> C[Excel Power Query and Data Model]
    C --> D[PivotTables and DAX measures]
    B --> E[Cross-check aggregate results]
    D --> E
    E --> F[Six charts and business insights]
    F --> G[Recommendations]
```

## Executive KPI summary

| KPI | Result |
|---|---:|
| Gross sales | 36,784,735.01 |
| Net sales | 33,054,402.38 |
| Total profit | 3,966,902.97 |
| Total discount | 3,730,378.40 |
| Profit margin | 12.00% |
| Average order value | 502.71 |
| Total quantity | 384,079 |
| Total orders | 65,752 |
| Repeat customer rate | 56.98% |
| Late orders | 36,048 |
| Late order rate | 54.82% |

Financial values are in source monetary units; the currency has not been confirmed. Sales and profit represent all recorded order statuses, not necessarily realized revenue.

## Visual analysis and six key business insights

The following charts are publication-safe reconstructions from the saved Excel chart values. The annual comparison uses only complete calendar years; the monthly chart retains all 37 months.

### 1. Annual sales and profit performance

![Annual sales and profit](Charts/01_Annual_Sales.png)

**Finding:** Recorded net sales fell from 11.06M in 2016 to 10.61M in 2017 (approximately 4.03%), even as orders increased from 20,859 to 21,866. Profit margin improved from 11.85% to 12.29%.

**Recommendation:** Investigate declining average order value and changes in product mix. Compare full-year periods only.

### 2. Monthly net sales trends

![Monthly net sales trend](Charts/02_Monthly_Trend.png)

**Finding:** September 2017 was the highest-selling month (1.03M). Recorded sales declined sharply from November 2017 onward.

**Recommendation:** Check transaction coverage and order status mix before attributing the decline to demand or seasonality.

### 3. Profit margin by discount group

![Profit margin by discount group](Charts/03_Discount_Margin.png)

| Discount group | Profit margin |
|---|---:|
| No discount | 13.09% |
| 1–10% | 12.03% |
| 11–20% | 11.88% |
| Above 20% | 11.65% |

**Finding:** The highest discount group had a margin 1.44 percentage points below the no-discount group.

**Recommendation:** Evaluate promotion performance by product and customer segment. This association does not establish causation.

### 4. Customer segment performance

![Customer segment contribution](Charts/04_Customer_Segments.png)

**Finding:** Consumers contributed 51.93% of recorded net sales, followed by Corporate (30.35%) and Home Office (17.73%). Corporate had the highest average order value (505.17).

**Recommendation:** Prioritize customer-segment analysis and test retention strategies while monitoring profitability, not just spending.

### 5. International market performance

![International market performance](Charts/05_Market_Performance.png)

**Finding:** Europe led net sales (9.77M) and total profit (1.17M), followed by LATAM. USCA had the highest market profit margin (12.39%).

**Recommendation:** Investigate market-specific cost, pricing and product mix differences before allocating resources.

### 6. Shipping mode performance

![Late order rate by shipping mode](Charts/06_Shipping_Performance.png)

| Shipping mode | Distinct orders | Late orders | Late order rate |
|---|---:|---:|---:|
| First Class | 10,079 | 9,602 | 95.27% |
| Second Class | 12,778 | 9,803 | 76.72% |
| Same Day | 3,571 | 1,648 | 46.15% |
| Standard Class | 39,324 | 14,995 | 38.13% |
| Overall | 65,752 | 36,048 | 54.82% |

**Finding:** First Class had the highest recorded late order rate, while Standard Class had the lowest.

**Recommendation:** Review promised delivery windows and fulfillment capacity for First Class and Second Class. The denominator includes canceled shipments, consistent with the SQL and Excel measures.

## Additional findings and anomalies

- Three products generated negative aggregate profit: SOLE E35 Elliptical, Bushnell Pro X7 Jolt Slope Rangefinder and SOLE E25 Elliptical.
- 11,768 of 20,652 customers placed more than one recorded order (56.98%); this is a historical repeat-purchase rate, not cohort retention.
- The highest-spending customer had negative aggregate profit, showing why spending and profitability must be evaluated separately.
- Some order-item losses exceed their recorded net sales. Investigate source profit definitions and costs before treating them as errors.

## SQL business questions

The [SQL analysis script](SQL_Exploratory_Data_Analysis.sql) contains 21 numbered queries:

| No. | Analysis |
|---:|---|
| 01 | Overall business performance |
| 02 | Profit margin and average order value |
| 03 | Descriptive sales statistics |
| 04 | Yearly sales and profit performance |
| 05 | Monthly sales and profit trends |
| 06 | Top five months by net sales |
| 07 | Order status and recorded sales |
| 08 | Discount impact on profitability |
| 09 | Top 10 loss-making order items |
| 10 | Top 10 products by net sales |
| 11 | Top 10 profitable products |
| 12 | Loss-making products |
| 13 | Product category performance |
| 14 | Customer segment performance |
| 15 | Top 10 customers by net sales |
| 16 | Repeat customer analysis |
| 17 | Top 10 countries by net sales |
| 18 | Market performance |
| 19 | Overall delivery performance |
| 20 | Shipping mode performance |
| 21 | Regional delivery performance |

SQL techniques include aggregate functions, conditional aggregation, `GROUP BY`, `HAVING`, `CASE`, `COUNT(DISTINCT ...)`, `NULLIF`, date functions, sorting, limits and a common table expression (CTE).

## KPI definitions and Excel measures

| Metric | Definition |
|---|---|
| Net sales | SUM(order_item_total) |
| Profit | SUM(order_profit_per_order) |
| Profit margin | Total profit / net sales |
| Average order value | Net sales / distinct orders |
| Repeat customer rate | Customers with more than one distinct order / total customers |
| Late order rate | Distinct orders with at least one late-delivery record / all distinct orders |

Example DAX measures used for Excel analysis (adapt table name to your Data Model):

```dax
Profit Margin := DIVIDE(SUM(supply_chain[order_profit_per_order]), SUM(supply_chain[order_item_total]), 0)
Total Orders := DISTINCTCOUNT(supply_chain[order_id])
Late Orders := CALCULATE(DISTINCTCOUNT(supply_chain[order_id]), supply_chain[delivery_status] = "Late delivery")
Late Order Rate := DIVIDE([Late Orders], [Total Orders], 0)
```

## Repository structure

```text
SWYNEX-Exploratory-Data-Analysis/
├── README.md
├── SQL_Exploratory_Data_Analysis.sql
└── Charts/
    ├── 01_Annual_Sales.png
    ├── 02_Monthly_Trend.png
    ├── 03_Discount_Margin.png
    ├── 04_Customer_Segments.png
    ├── 05_Market_Performance.png
    └── 06_Shipping_Performance.png
```

## How to reproduce

1. Obtain the original dataset from the source links and follow the Task 1 cleaning workflow. Create the `dataco_analytics.supply_chain` table with appropriate types and standardized country names.
2. Open `SQL_Exploratory_Data_Analysis.sql` in MySQL Workbench and run the 21 queries against the cleaned table.
3. In Excel, connect to the local MySQL database using Power Query and load the cleaned table into the Data Model. Create PivotTables for years, months, discount groups, customer segments, markets and shipping modes.
4. Use the weighted profit margin and distinct-order measures above. Compare chart totals against the SQL results and export aggregate-only chart images.

## Limitations and responsible use

- The dataset ends on 31 January 2018; 2018 is not comparable to a full year.
- Recorded sales include pending, canceled and other statuses. A realized-revenue definition requires further business confirmation.
- Delivery measures include canceled shipments in their denominator. Confirm order-level status consistency before using these as operational SLA metrics.
- Discount relationships are descriptive, not causal. Missing source information and rounded ratios are preserved from Task 1.
- The saved Excel values were inspected; the live MySQL connection was not refreshed and the full SQL script was not independently rerun during documentation.
- Do not publish the full workbook, raw transactions, customer names, addresses or other identifying information.

## Conclusion

Task 2 delivers 21 SQL business analyses, six Excel-based visualizations and actionable findings across sales, profitability, customer segments, markets and logistics. The results provide a foundation for the next internship task: interactive dashboard development in Power BI.

## Acknowledgments

Dataset: DataCo Smart Supply Chain for Big Data Analysis, Fabian Constante, Fernando Silva and António Pereira. See the [original dataset record](https://data.mendeley.com/datasets/8gx2fvg2k6/5) for source attribution and licence terms. The analysis and chart presentation are derived from the Task 1 cleaned dataset.

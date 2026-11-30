> Archived phase documentation; see the [final case study](../README.md) for current project status and the final repository layout.

# E-Commerce Sales & Supply Chain Analysis

**SWYNEX Technologies | Data Analyst Internship | Task 1 – Data Cleaning & Preparation**

## Project overview

This project prepares the DataCo Smart Supply Chain dataset for reliable business analysis using MySQL. The objective is to transform raw e-commerce transaction data into a structured, validated dataset suitable for exploratory data analysis (EDA) and interactive Power BI dashboards.

The cleaning process preserves all original records and columns, standardizes inconsistent country names, handles missing values without inventing information, and validates financial calculations while retaining the original monetary amounts.

## Business objectives

The prepared dataset supports the following planned analyses:

- **Sales:** Analyze revenue, order volume and monthly sales trends.
- **Profitability:** Identify profitable and loss-making products, categories and regions.
- **Customers:** Understand customer segments and purchasing patterns.
- **Products:** Evaluate product and category performance.
- **Markets:** Compare sales across countries and regions.
- **Supply chain:** Evaluate shipping performance, delivery delays and late-delivery risk.

These business analyses and dashboard development are planned for subsequent internship tasks; they are not claimed as completed in Task 1.

## Dataset summary

| Metric | Verified result |
| --- | ---: |
| Transaction line items | 180,519 |
| Columns | 53 |
| Unique orders | 65,752 |
| Unique customers | 20,652 |
| Unique products | 118 |
| Order countries and territories | 164 |
| Order date range | 2015-01-01 to 2018-01-31 |
| Data granularity | One row per order item |

**Source:** DataCo Smart Supply Chain for Big Data Analysis.

- [Kaggle dataset](https://www.kaggle.com/datasets/shashwatwork/dataco-smart-supply-chain-for-big-data-analysis)
- [Original research dataset – Mendeley Data](https://data.mendeley.com/datasets/8gx2fvg2k6/5)
- Source file: `DataCoSupplyChainDataset.csv`
- Data dictionary: `DescriptionDataCoSupplyChain.csv`

## Tools and technologies

| Tool | Purpose |
| --- | --- |
| MySQL | Database creation, data import, cleaning and validation |
| MySQL Workbench | SQL development and execution |
| Microsoft Excel / Power Query | Retrieve cleaned MySQL data and export a UTF-8 CSV |
| GitHub | Project code and documentation |
| Power BI | Planned dashboard development |

## Data cleaning workflow

```mermaid
flowchart TD
    A[Original DataCo CSV] --> B[MySQL typed table]
    B --> C[Import and missing-value treatment]
    C --> D[Duplicate and business-rule validation]
    D --> E[Country name standardization]
    E --> F[Financial consistency checks]
    F --> G[Final data quality validation]
    G --> H[Private UTF-8 cleaned CSV]
    H --> I[Planned EDA and Power BI dashboards]
```

### 1. Database setup and data import

Created the `dataco_analytics` database and the `supply_chain` table with all 53 source fields in their original order, using consistent snake_case column names.

Appropriate data types were assigned during table creation: `INT` for identifiers and quantities, `TINYINT UNSIGNED` for shipping days and binary flags, `DECIMAL` for monetary amounts and ratios, `DATETIME` for dates, and `VARCHAR`/`TEXT` for descriptive values. ZIP codes were retained as text to avoid unnecessary numeric conversion.

The CSV was imported using `LOAD DATA LOCAL INFILE`, with the source encoding and line endings specified. `STR_TO_DATE()` converted the two date fields during import.

### 2. Missing-value treatment

Blank values in four fields were standardized to SQL `NULL` using `NULLIF()` and `TRIM()` during import. Missing information was not replaced with fabricated values.

| Column | Missing records | Treatment |
| --- | ---: | --- |
| `product_description` | 180,519 | Retained as NULL |
| `order_zipcode` | 155,679 | Retained as NULL |
| `customer_lname` | 8 | Retained as NULL |
| `customer_zipcode` | 3 | Retained as NULL |

The remaining 49 columns have no missing values in the validated CSV. The entirely missing product description field was retained to preserve the source schema.

### 3. Duplicate verification and primary key

The `order_item_id` field was verified as unique and non-null, then assigned as the primary key. Repeated order IDs were retained because a single order can contain multiple order items.

```sql
SELECT COUNT(*) AS total_records,
       COUNT(DISTINCT order_item_id) AS unique_items
FROM supply_chain;
```

Both counts equal 180,519. No duplicate records were removed because none were identified.

### 4. Country standardization

The customer country value `EE. UU.` was standardized to `United States`. A separate `country_mapping` lookup table containing 164 country and territory mappings was used to standardize order country names with a single `UPDATE JOIN`.

Examples include `Alemania` → `Germany`, `España` → `Spain`, and `Japón` → `Japan`. Existing suitable names were retained. Binary casts were used for exact text matching, and the session's safe-update setting was restored after the updates.

### 5. Business-rule validation

Checked for nonpositive order quantities, negative sales and prices, negative discounts, discount rates outside 0–1, invalid delivery risk flags and shipping dates earlier than order dates. The recorded MySQL checks returned zero violations. Negative profit amounts were retained because losses are meaningful business information.

### 6. Financial consistency validation

Compared the source financial amounts with the following relationships:

| Metric | Validation relationship | Allowed absolute difference |
| --- | --- | --- |
| Gross sales | Quantity × item product price | 0.01 |
| Net sales | Gross sales − discount | 0.011 |
| Discount | Gross sales × discount rate | Gross sales × 0.005 + 0.011 |
| Profit | Net sales × profit ratio | Net sales × 0.005 + 0.011 |

Initial checks identified discrepancies when a strict 0.01 tolerance was applied to all calculations. Further investigation showed that these differences were consistent with rounding of the stored ratios. The final checks returned zero discrepancies beyond the stated tolerances, which were also verified in the exported CSV. Original financial amounts were retained rather than recalculated from rounded ratios.

## Final data quality results

| Validation metric | Raw dataset | Cleaned dataset |
| --- | ---: | ---: |
| Rows | 180,519 | 180,519 |
| Columns | 53 | 53 |
| Exact duplicate rows | 0 | 0 |
| Distinct order countries and territories | 164 | 164 |
| Records removed | — | 0 |
| Columns removed | — | 0 |
| Country naming | Mixed-language labels | Standardized labels |
| Dates | Source text format | MySQL DATETIME |
| Missing information | Blank source fields | SQL NULL |

**Outcome:** The validated dataset retains the complete source structure and is ready for the next analytical phase, subject to the documented limitations.

## SQL skills demonstrated

`CREATE DATABASE` · `CREATE TABLE` · `LOAD DATA LOCAL INFILE` · `UPDATE` · `UPDATE JOIN` · `LEFT JOIN` · `ALTER TABLE` · `PRIMARY KEY` · `COUNT` · `DISTINCT` · `SUM` · `NULLIF` · `TRIM` · `STR_TO_DATE` · `CAST` · `ABS` · `ROUND` · `INFORMATION_SCHEMA`

## Repository structure

```text
E-Commerce-Sales-Supply-Chain-Analysis/
├── SQL_Data_Cleaning.sql
├── DescriptionDataCoSupplyChain.csv
└── README.md
```

Optional: add a `Screenshots/` folder containing non-sensitive execution and validation evidence.

The raw and cleaned transaction CSV files are intentionally excluded from the public repository because they contain customer-level information. The cleaned CSV is maintained privately for subsequent internship tasks.

## How to reproduce the project

1. Download the original dataset using the source link above and extract `DataCoSupplyChainDataset.csv`.
2. Install MySQL and MySQL Workbench and connect to a trusted local MySQL server.
3. Enable local file imports on the server and client if required (`local_infile` and the Workbench connection option `OPT_LOCAL_INFILE=1`).
4. Open `SQL_Data_Cleaning.sql` and replace the example `C:/YourFolder/DataCoSupplyChainDataset.csv` path with your actual source file path.
5. Run the script in order against a fresh database. Review the import warnings, duplicate checks and country mapping coverage before continuing with the corresponding transformations.
6. Confirm the final validation output matches the results documented above.
7. To create a private CSV, connect Excel Power Query to the MySQL database, select `supply_chain`, load the full table and save as **CSV UTF-8 (Comma delimited)**.

The SQL script is intended for a fresh setup, not repeated execution against an existing database. The individual operations were executed in MySQL during development; the consolidated final script has not been independently rerun end-to-end on a fresh server.

## Data limitations and privacy

- The source contains 130 order-city records and 293 order-state records with question-mark characters. These values match the raw dataset by order item ID and were retained rather than guessing the intended spellings.
- Some shipping and financial fields require careful interpretation when defining dashboard KPIs. Stored financial ratios are rounded; use the original monetary columns for aggregated sales and profit calculations.
- Missing product descriptions and ZIP codes remain unknown and should not be interpreted as zero.
- The private Excel-exported CSV uses UTF-8 with BOM and dates formatted as `DD-MM-YYYY HH:MM`. Use the appropriate date locale when importing into Power BI.
- Customer names, contact fields, addresses and detailed location data must not be included in public transaction exports or screenshots.

## Project progress

| Internship task | Status |
| --- | --- |
| Task 1 – Data Cleaning & Preparation | Technical work completed; submission pending |
| Task 2 – Exploratory Data Analysis | Planned |
| Task 3 – Interactive Dashboard | Planned |
| Task 4 – Final Data Analytics Project | Planned |

## Dataset attribution

Credit to Fabian Constante, Fernando Silva and António Pereira, *DataCo Smart Supply Chain for Big Data Analysis*, Mendeley Data, version 5. See the [original publication](https://data.mendeley.com/datasets/8gx2fvg2k6/5) for source documentation and licence terms.

Modifications for this project include schema naming and data typing, missing-value representation, and country name standardization. No source transaction data is redistributed in this repository.



## Dataset Access
The original and cleaned datasets are stored in Google Drive due to their large file sizes.

| Dataset | Description |
|---|---|
| Raw Dataset | Original DataCo Smart Supply Chain dataset |
| Cleaned Dataset | Dataset cleaned and validated using MySQL |

Full datasets are available privately to authorized reviewers on request.

### Dataset Specifications
- Total Records: 180,519
- Total Columns: 53
- Unique Orders: 65,752
- Unique Customers: 20,652
- Unique Products: 118
- Countries and Territories: 164
- Duplicate Records: 0

Access to the full datasets is restricted to authorized reviewers to protect customer information.

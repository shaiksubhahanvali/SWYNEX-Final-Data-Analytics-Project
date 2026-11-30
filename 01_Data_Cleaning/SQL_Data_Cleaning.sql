/*
========================================================
PROJECT : E-Commerce Sales & Supply Chain Analysis
TASK    : Data Cleaning & Preparation
COMPANY : SWYNEX Technologies
TOOL    : MySQL
DATASET : DataCo Smart Supply Chain
RECORDS : 180519
COLUMNS : 53
========================================================
*/

-- Create database
CREATE DATABASE dataco_analytics;
USE dataco_analytics;
-- Create supply chain table

CREATE TABLE supply_chain (
    payment_type VARCHAR(20),
    actual_shipping_days TINYINT UNSIGNED,
    scheduled_shipping_days TINYINT UNSIGNED,
    benefit_per_order DECIMAL(20,10),
    sales_per_customer DECIMAL(20,10),
    delivery_status VARCHAR(30),
    late_delivery_risk TINYINT UNSIGNED,
    category_id INT,
    category_name VARCHAR(50),
    customer_city VARCHAR(50),
    customer_country VARCHAR(50),
    customer_email VARCHAR(100),
    customer_fname VARCHAR(50),
    customer_id INT,
    customer_lname VARCHAR(50),
    customer_password VARCHAR(100),
    customer_segment VARCHAR(30),
    customer_state VARCHAR(50),
    customer_street VARCHAR(100),
    customer_zipcode VARCHAR(20),
    department_id INT,
    department_name VARCHAR(50),
    latitude DECIMAL(14,10),
    longitude DECIMAL(14,10),
    market VARCHAR(50),
    order_city VARCHAR(100),
    order_country VARCHAR(100),
    order_customer_id INT,
    order_date DATETIME,
    order_id INT,
    order_item_cardprod_id INT,
    order_item_discount DECIMAL(20,10),
    order_item_discount_rate DECIMAL(15,10),
    order_item_id INT,
    order_item_product_price DECIMAL(20,10),
    order_item_profit_ratio DECIMAL(15,10),
    order_item_quantity INT,
    sales DECIMAL(20,10),
    order_item_total DECIMAL(20,10),
    order_profit_per_order DECIMAL(20,10),
    order_region VARCHAR(50),
    order_state VARCHAR(100),
    order_status VARCHAR(30),
    order_zipcode VARCHAR(20),
    product_card_id INT,
    product_category_id INT,
    product_description TEXT,
    product_image VARCHAR(255),
    product_name VARCHAR(100),
    product_price DECIMAL(20,10),
    product_status TINYINT UNSIGNED,
    shipping_date DATETIME,
    shipping_mode VARCHAR(30)
) DEFAULT CHARACTER SET utf8mb4;


-- Import dataset

LOAD DATA LOCAL INFILE
'C:/YourFolder/DataCoSupplyChainDataset.csv'
INTO TABLE supply_chain
CHARACTER SET latin1
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    payment_type,
    actual_shipping_days,
    scheduled_shipping_days,
    benefit_per_order,
    sales_per_customer,
    delivery_status,
    late_delivery_risk,
    category_id,
    category_name,
    customer_city,
    customer_country,
    customer_email,
    customer_fname,
    customer_id,
    @customer_lname,
    customer_password,
    customer_segment,
    customer_state,
    customer_street,
    @customer_zipcode,
    department_id,
    department_name,
    latitude,
    longitude,
    market,
    order_city,
    order_country,
    order_customer_id,
    @order_date,
    order_id,
    order_item_cardprod_id,
    order_item_discount,
    order_item_discount_rate,
    order_item_id,
    order_item_product_price,
    order_item_profit_ratio,
    order_item_quantity,
    sales,
    order_item_total,
    order_profit_per_order,
    order_region,
    order_state,
    order_status,
    @order_zipcode,
    product_card_id,
    product_category_id,
    @product_description,
    product_image,
    product_name,
    product_price,
    product_status,
    @shipping_date,
    shipping_mode
)
SET
    customer_lname = NULLIF(TRIM(@customer_lname), ''),
    customer_zipcode = NULLIF(TRIM(@customer_zipcode), ''),
    order_zipcode = NULLIF(TRIM(@order_zipcode), ''),
    product_description = NULLIF(TRIM(@product_description), ''),
    order_date = STR_TO_DATE(@order_date, '%m/%d/%Y %H:%i'),
    shipping_date = STR_TO_DATE(@shipping_date, '%m/%d/%Y %H:%i');
    
-- Check import warnings
SHOW WARNINGS;

-- Validate imported records
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_item_id) AS unique_items,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(order_date IS NULL) AS missing_order_dates,
    SUM(shipping_date IS NULL) AS missing_shipping_dates
FROM supply_chain;

-- Check missing values and duplicate records
SELECT
    COUNT(*) AS total_records,
    COUNT(*) - COUNT(DISTINCT order_item_id) AS duplicate_or_null_ids,
    SUM(product_description IS NULL) AS missing_description,
    SUM(order_zipcode IS NULL) AS missing_order_zipcode,
    SUM(customer_lname IS NULL) AS missing_last_name,
    SUM(customer_zipcode IS NULL) AS missing_customer_zipcode
FROM supply_chain;

-- Establish unique record identification
ALTER TABLE supply_chain
ADD PRIMARY KEY (order_item_id);

-- Examine country values
SELECT DISTINCT customer_country FROM supply_chain;
SELECT DISTINCT order_country FROM supply_chain ORDER BY order_country;

-- Identify invalid business values
SELECT
    SUM(order_item_quantity <= 0) AS invalid_quantity,
    SUM(sales < 0) AS negative_sales,
    SUM(product_price < 0) AS invalid_price,
    SUM(order_item_discount < 0) AS invalid_discount,
    SUM(order_item_discount_rate NOT BETWEEN 0 AND 1)
        AS invalid_discount_rate,
    SUM(late_delivery_risk NOT IN (0,1))
        AS invalid_delivery_risk,
    SUM(shipping_date < order_date) AS invalid_shipping_date
FROM supply_chain;

-- Standardize customer country names

SET @previous_safe_updates = @@SESSION.sql_safe_updates;
SET SESSION sql_safe_updates = 0;

UPDATE supply_chain
SET customer_country = 'United States'
WHERE customer_country = 'EE. UU.';

SET SESSION sql_safe_updates = @previous_safe_updates;

-- Country standardization
USE dataco_analytics;
SET NAMES utf8mb4;

CREATE TABLE country_mapping (
    original_country VARCHAR(100) PRIMARY KEY,
    standardized_country VARCHAR(100) NOT NULL
) DEFAULT CHARACTER SET utf8mb4;

INSERT INTO country_mapping (original_country, standardized_country)
VALUES
    ('Afganistán', 'Afghanistan'),
    ('Albania', 'Albania'),
    ('Alemania', 'Germany'),
    ('Angola', 'Angola'),
    ('Arabia Saudí', 'Saudi Arabia'),
    ('Argelia', 'Algeria'),
    ('Argentina', 'Argentina'),
    ('Armenia', 'Armenia'),
    ('Australia', 'Australia'),
    ('Austria', 'Austria'),
    ('Azerbaiyán', 'Azerbaijan'),
    ('Bangladés', 'Bangladesh'),
    ('Barbados', 'Barbados'),
    ('Baréin', 'Bahrain'),
    ('Bélgica', 'Belgium'),
    ('Belice', 'Belize'),
    ('Benín', 'Benin'),
    ('Bielorrusia', 'Belarus'),
    ('Bolivia', 'Bolivia'),
    ('Bosnia y Herzegovina', 'Bosnia and Herzegovina'),
    ('Botsuana', 'Botswana'),
    ('Brasil', 'Brazil'),
    ('Bulgaria', 'Bulgaria'),
    ('Burkina Faso', 'Burkina Faso'),
    ('Burundi', 'Burundi'),
    ('Bután', 'Bhutan'),
    ('Camboya', 'Cambodia'),
    ('Camerún', 'Cameroon'),
    ('Canada', 'Canada'),
    ('Chad', 'Chad'),
    ('Chile', 'Chile'),
    ('China', 'China'),
    ('Chipre', 'Cyprus'),
    ('Colombia', 'Colombia'),
    ('Corea del Sur', 'South Korea'),
    ('Costa de Marfil', 'Côte d''Ivoire'),
    ('Costa Rica', 'Costa Rica'),
    ('Croacia', 'Croatia'),
    ('Cuba', 'Cuba'),
    ('Dinamarca', 'Denmark'),
    ('Ecuador', 'Ecuador'),
    ('Egipto', 'Egypt'),
    ('El Salvador', 'El Salvador'),
    ('Emiratos Árabes Unidos', 'United Arab Emirates'),
    ('Eritrea', 'Eritrea'),
    ('Eslovaquia', 'Slovakia'),
    ('Eslovenia', 'Slovenia'),
    ('España', 'Spain'),
    ('Estados Unidos', 'United States'),
    ('Estonia', 'Estonia'),
    ('Etiopía', 'Ethiopia'),
    ('Filipinas', 'Philippines'),
    ('Finlandia', 'Finland'),
    ('Francia', 'France'),
    ('Gabón', 'Gabon'),
    ('Georgia', 'Georgia'),
    ('Ghana', 'Ghana'),
    ('Grecia', 'Greece'),
    ('Guadalupe', 'Guadeloupe'),
    ('Guatemala', 'Guatemala'),
    ('Guayana Francesa', 'French Guiana'),
    ('Guinea', 'Guinea'),
    ('Guinea Ecuatorial', 'Equatorial Guinea'),
    ('Guinea-Bissau', 'Guinea-Bissau'),
    ('Guyana', 'Guyana'),
    ('Haití', 'Haiti'),
    ('Honduras', 'Honduras'),
    ('Hong Kong', 'Hong Kong'),
    ('Hungría', 'Hungary'),
    ('India', 'India'),
    ('Indonesia', 'Indonesia'),
    ('Irak', 'Iraq'),
    ('Irán', 'Iran'),
    ('Irlanda', 'Ireland'),
    ('Israel', 'Israel'),
    ('Italia', 'Italy'),
    ('Jamaica', 'Jamaica'),
    ('Japón', 'Japan'),
    ('Jordania', 'Jordan'),
    ('Kazajistán', 'Kazakhstan'),
    ('Kenia', 'Kenya'),
    ('Kirguistán', 'Kyrgyzstan'),
    ('Kuwait', 'Kuwait'),
    ('Laos', 'Laos'),
    ('Lesoto', 'Lesotho'),
    ('Líbano', 'Lebanon'),
    ('Liberia', 'Liberia'),
    ('Libia', 'Libya'),
    ('Lituania', 'Lithuania'),
    ('Luxemburgo', 'Luxembourg'),
    ('Macedonia', 'North Macedonia'),
    ('Madagascar', 'Madagascar'),
    ('Malasia', 'Malaysia'),
    ('Mali', 'Mali'),
    ('Marruecos', 'Morocco'),
    ('Martinica', 'Martinique'),
    ('Mauritania', 'Mauritania'),
    ('México', 'Mexico'),
    ('Moldavia', 'Moldova'),
    ('Mongolia', 'Mongolia'),
    ('Montenegro', 'Montenegro'),
    ('Mozambique', 'Mozambique'),
    ('Myanmar (Birmania)', 'Myanmar'),
    ('Namibia', 'Namibia'),
    ('Nepal', 'Nepal'),
    ('Nicaragua', 'Nicaragua'),
    ('Níger', 'Niger'),
    ('Nigeria', 'Nigeria'),
    ('Noruega', 'Norway'),
    ('Nueva Zelanda', 'New Zealand'),
    ('Omán', 'Oman'),
    ('Países Bajos', 'Netherlands'),
    ('Pakistán', 'Pakistan'),
    ('Panamá', 'Panama'),
    ('Papúa Nueva Guinea', 'Papua New Guinea'),
    ('Paraguay', 'Paraguay'),
    ('Perú', 'Peru'),
    ('Polonia', 'Poland'),
    ('Portugal', 'Portugal'),
    ('Qatar', 'Qatar'),
    ('Reino Unido', 'United Kingdom'),
    ('República Centroafricana', 'Central African Republic'),
    ('República Checa', 'Czechia'),
    ('República de Gambia', 'Gambia'),
    ('República del Congo', 'Republic of the Congo'),
    ('República Democrática del Congo', 'Democratic Republic of the Congo'),
    ('República Dominicana', 'Dominican Republic'),
    ('Ruanda', 'Rwanda'),
    ('Rumania', 'Romania'),
    ('Rusia', 'Russia'),
    ('Sáhara Occidental', 'Western Sahara'),
    ('Senegal', 'Senegal'),
    ('Serbia', 'Serbia'),
    ('Sierra Leona', 'Sierra Leone'),
    ('Singapur', 'Singapore'),
    ('Siria', 'Syria'),
    ('Somalia', 'Somalia'),
    ('Sri Lanka', 'Sri Lanka'),
    ('Suazilandia', 'Eswatini'),
    ('SudAfrica', 'South Africa'),
    ('Sudán', 'Sudan'),
    ('Sudán del Sur', 'South Sudan'),
    ('Suecia', 'Sweden'),
    ('Suiza', 'Switzerland'),
    ('Surinam', 'Suriname'),
    ('Tailandia', 'Thailand'),
    ('Taiwán', 'Taiwan'),
    ('Tanzania', 'Tanzania'),
    ('Tayikistán', 'Tajikistan'),
    ('Togo', 'Togo'),
    ('Trinidad y Tobago', 'Trinidad and Tobago'),
    ('Túnez', 'Tunisia'),
    ('Turkmenistán', 'Turkmenistan'),
    ('Turquía', 'Türkiye'),
    ('Ucrania', 'Ukraine'),
    ('Uganda', 'Uganda'),
    ('Uruguay', 'Uruguay'),
    ('Uzbekistán', 'Uzbekistan'),
    ('Venezuela', 'Venezuela'),
    ('Vietnam', 'Vietnam'),
    ('Yemen', 'Yemen'),
    ('Yibuti', 'Djibouti'),
    ('Zambia', 'Zambia'),
    ('Zimbabue', 'Zimbabwe');

-- Check country mapping coverage
SELECT DISTINCT s.order_country
FROM supply_chain s
LEFT JOIN country_mapping c
    ON CAST(s.order_country AS BINARY) = CAST(c.original_country AS BINARY)
WHERE c.original_country IS NULL;

-- Update only changed names
SET @previous_safe_updates = @@SESSION.sql_safe_updates;
SET SESSION sql_safe_updates = 0;

UPDATE supply_chain s
JOIN country_mapping c
    ON CAST(s.order_country AS BINARY) =
       CAST(c.original_country AS BINARY)
SET s.order_country = c.standardized_country
WHERE CAST(s.order_country AS BINARY) <>
      CAST(c.standardized_country AS BINARY);

SET SESSION sql_safe_updates = @previous_safe_updates;

-- Verify record count and distinct countries
SELECT COUNT(*) AS total_records,
       COUNT(DISTINCT order_country) AS distinct_countries
FROM supply_chain;


-- Financial consistency validation
SELECT
    SUM(ABS(sales -
        (order_item_quantity * order_item_product_price)) > 0.01)
        AS sales_mismatch,
    SUM(ABS(order_item_total -
        (sales - order_item_discount)) > 0.01)
        AS net_sales_mismatch,
    SUM(ABS(order_item_discount -
        (sales * order_item_discount_rate)) > 0.01)
        AS discount_mismatch,
    SUM(ABS(order_profit_per_order -
        (order_item_total * order_item_profit_ratio)) > 0.01)
        AS profit_mismatch
FROM supply_chain;

-- Investigate financial discrepancies
SELECT
    ROUND(MAX(ABS(order_item_total -
        (sales - order_item_discount))), 6)
        AS max_net_sales_difference,
    ROUND(MAX(ABS(order_item_discount -
        (sales * order_item_discount_rate))), 6)
        AS max_discount_difference,
    ROUND(MAX(ABS(order_profit_per_order -
        (order_item_total * order_item_profit_ratio))), 6)
        AS max_profit_difference
FROM supply_chain;

-- Investigate profit calculation
SELECT
    order_item_id,
    order_item_total,
    order_item_profit_ratio,
    order_profit_per_order AS original_profit,
    ROUND(order_item_total * order_item_profit_ratio, 2)
        AS calculated_profit,
    ROUND(order_profit_per_order -
        (order_item_total * order_item_profit_ratio), 6)
        AS difference
FROM supply_chain
WHERE ABS(order_profit_per_order - (order_item_total * order_item_profit_ratio)) > 0.01
ORDER BY ABS(difference) DESC
LIMIT 10;

-- Validate financial values with rounding tolerance
SELECT
    SUM(ABS(order_item_total -
        (sales - order_item_discount)) > 0.011)
        AS net_sales_mismatch,
    SUM(ABS(order_item_discount -
        (sales * order_item_discount_rate))
        > (sales * 0.005 + 0.011))
        AS discount_mismatch,
    SUM(ABS(order_profit_per_order -
        (order_item_total * order_item_profit_ratio))
        > (order_item_total * 0.005 + 0.011))
        AS profit_mismatch
FROM supply_chain;

-- Final data quality validation
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_item_id) AS unique_items,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT product_card_id) AS total_products,
    COUNT(DISTINCT order_country) AS total_countries,
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date
FROM supply_chain;

-- Verify column count
SELECT COUNT(*) AS total_columns
FROM information_schema.columns
WHERE table_schema = 'dataco_analytics'
AND table_name = 'supply_chain';
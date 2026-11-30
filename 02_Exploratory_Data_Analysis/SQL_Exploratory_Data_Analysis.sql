/*
========================================================
PROJECT : E-Commerce Sales & Supply Chain Analysis
TASK    : Task 2 - Exploratory Data Analysis
COMPANY : SWYNEX Technologies
TOOL    : MySQL
DATASET : DataCo Smart Supply Chain
========================================================
*/

USE dataco_analytics;

-- 01. Overall business performance
SELECT
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit,
    ROUND(SUM(order_item_discount), 2) AS total_discount,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(order_item_quantity) AS total_quantity
FROM supply_chain;

-- 02. Profit margin and average order value
SELECT
    ROUND(
        SUM(order_profit_per_order) * 100 /
        NULLIF(SUM(order_item_total), 0), 2) AS profit_margin_pct,
    ROUND(
        SUM(order_item_total) /
        NULLIF(COUNT(DISTINCT order_id), 0), 2) AS average_order_value
FROM supply_chain;

-- 03. Descriptive sales statistics
SELECT
    ROUND(MIN(sales), 2) AS minimum_sales,
    ROUND(MAX(sales), 2) AS maximum_sales,
    ROUND(AVG(sales), 2) AS average_sales,
    ROUND(STDDEV_POP(sales), 2) AS sales_std_deviation,
    ROUND(AVG(order_item_discount_rate) * 100, 2) AS average_discount_pct
FROM supply_chain;

-- 04. Yearly sales and profit performance
SELECT
    YEAR(order_date) AS order_year,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS gross_sales,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit,
    ROUND(SUM(order_profit_per_order) * 100 /
        NULLIF(SUM(order_item_total), 0), 2) AS profit_margin_pct
FROM supply_chain
GROUP BY YEAR(order_date)
ORDER BY order_year;

-- 05. Monthly sales and profit trends
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS order_month,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit
FROM supply_chain
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY order_month;

-- 06. Top five months by net sales
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS order_month,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit
FROM supply_chain
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY net_sales DESC
LIMIT 5;

-- 07. Order status and recorded sales
SELECT
    order_status,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit
FROM supply_chain
GROUP BY order_status
ORDER BY net_sales DESC;

-- 08. Discount impact on profitability

SELECT
    CASE
        WHEN order_item_discount_rate = 0 THEN 'No Discount'
        WHEN order_item_discount_rate <= 0.10 THEN '1-10%'
        WHEN order_item_discount_rate <= 0.20 THEN '11-20%'
        ELSE 'Above 20%'
    END AS discount_group,
    COUNT(*) AS total_items,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit,
    ROUND(SUM(order_profit_per_order) * 100 /
        NULLIF(SUM(order_item_total), 0), 2) AS profit_margin_pct
FROM supply_chain
GROUP BY discount_group
ORDER BY MIN(order_item_discount_rate);

-- 09. Top 10 loss-making order items
SELECT
    order_id,
    order_item_id,
    product_name,
    category_name,
    order_item_total AS net_sales,
    ROUND(order_profit_per_order, 2) AS profit
FROM supply_chain
WHERE order_profit_per_order < 0
ORDER BY profit ASC
LIMIT 10;

-- 10. Top 10 products by net sales
SELECT
    product_card_id,
    product_name,
    SUM(order_item_quantity) AS total_quantity,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit
FROM supply_chain
GROUP BY product_card_id, product_name
ORDER BY net_sales DESC
LIMIT 10;

-- 11. Top 10 profitable products
SELECT
    product_card_id,
    product_name,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit,
    ROUND(SUM(order_profit_per_order) * 100 /
        NULLIF(SUM(order_item_total), 0), 2) AS profit_margin_pct
FROM supply_chain
GROUP BY product_card_id, product_name
ORDER BY total_profit DESC
LIMIT 10;

-- 12. Loss-making products
SELECT
    product_card_id,
    product_name,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit
FROM supply_chain
GROUP BY product_card_id, product_name
HAVING SUM(order_profit_per_order) < 0
ORDER BY total_profit;

-- 13. Product category performance
SELECT
    category_name,
    SUM(order_item_quantity) AS total_quantity,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit,
    ROUND(SUM(order_profit_per_order) * 100 /
        NULLIF(SUM(order_item_total), 0), 2) AS profit_margin_pct
FROM supply_chain
GROUP BY category_name
ORDER BY net_sales DESC;

-- 14. Customer segment performance
SELECT
    customer_segment,
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit,
    ROUND(SUM(order_item_total) /
        NULLIF(COUNT(DISTINCT order_id), 0), 2) AS avg_order_value
FROM supply_chain
GROUP BY customer_segment
ORDER BY net_sales DESC;

-- 15. Top 10 customers by net sales
SELECT
    customer_id,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(order_item_total), 2) AS total_spending,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit
FROM supply_chain
GROUP BY customer_id
ORDER BY total_spending DESC
LIMIT 10;

-- 16. Repeat customer analysis
WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS total_orders
    FROM supply_chain
    GROUP BY customer_id )
SELECT
    COUNT(*) AS total_customers,
    SUM(total_orders = 1) AS one_time_customers,
    SUM(total_orders > 1) AS repeat_customers,
    ROUND(AVG(total_orders > 1) * 100, 2)
        AS repeat_customer_rate
FROM customer_orders;

-- 17. Top 10 countries by net sales
SELECT
    order_country,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit,
    ROUND(SUM(order_profit_per_order) * 100 /
        NULLIF(SUM(order_item_total), 0), 2) AS profit_margin_pct
FROM supply_chain
GROUP BY order_country
ORDER BY net_sales DESC
LIMIT 10;

-- 18. Market performance
SELECT
    market,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(SUM(order_profit_per_order), 2) AS total_profit,
    ROUND(SUM(order_profit_per_order) * 100 /
        NULLIF(SUM(order_item_total), 0), 2) AS profit_margin_pct
FROM supply_chain
GROUP BY market
ORDER BY net_sales DESC;

-- 19. Overall delivery performance
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT CASE
        WHEN delivery_status = 'Late delivery'
        THEN order_id
    END) AS late_orders,
    COUNT(DISTINCT CASE
        WHEN delivery_status = 'Shipping canceled'
        THEN order_id
    END) AS canceled_shipping_orders,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN delivery_status = 'Late delivery'
            THEN order_id
        END) * 100.0 /
        NULLIF(COUNT(DISTINCT order_id), 0), 2 ) AS late_order_pct
FROM supply_chain;

-- 20. Shipping mode performance
SELECT
    shipping_mode,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT CASE
        WHEN delivery_status = 'Late delivery'
        THEN order_id
    END) AS late_orders,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN delivery_status = 'Late delivery'
            THEN order_id
        END) * 100.0 /
        NULLIF(COUNT(DISTINCT order_id), 0), 2
    ) AS late_order_pct
FROM supply_chain
GROUP BY shipping_mode
ORDER BY late_order_pct;

-- 21. Regional delivery performance
SELECT
    order_region,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT CASE
        WHEN delivery_status = 'Late delivery'
        THEN order_id
    END) AS late_orders,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN delivery_status = 'Late delivery'
            THEN order_id
        END) * 100.0 /
        NULLIF(COUNT(DISTINCT order_id), 0), 2
    ) AS late_order_pct
FROM supply_chain
GROUP BY order_region
ORDER BY late_order_pct DESC;
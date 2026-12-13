
-- ============================================================
-- SSB TECHNICAL ASSESSMENT
-- 06. BUSINESS ANALYSIS
-- ============================================================
-- Purpose:
-- Analyze sales performance, outlet performance, menu
-- performance, category contribution, and profitability.
--
-- Source: analytical_dataset
-- Grain: Depends on each analytical query.
--
-- Notes:
-- 1. Revenue includes all valid sales transactions.
-- 2. COGS and gross profit are calculated only where COGS
--    is available.
-- 3. Gross margin uses revenue from transactions with COGS.
-- 4. Missing COGS is not treated as zero.
-- ============================================================


-- 1. OVERALL BUSINESS PERFORMANCE
-- Get the main business KPIs.

SELECT
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity,
    SUM(revenue) AS total_revenue,

    COUNT(*) FILTER (
        WHERE cogs IS NOT NULL
    ) AS transactions_with_cogs,

    COUNT(*) FILTER (
        WHERE cogs IS NULL
    ) AS transactions_without_cogs,

    SUM(cogs) AS total_cogs,
    SUM(gross_profit) AS total_gross_profit,

    SUM(gross_profit) /
        NULLIF(
            SUM(CASE WHEN cogs IS NOT NULL THEN revenue END),
            0
        ) * 100 AS gross_margin_percentage

FROM analytical_dataset;


-- 2. MONTHLY SALES PERFORMANCE
-- Identify monthly revenue and profitability trends.

SELECT
    DATE_TRUNC('month', transaction_date)::DATE AS sales_month,

    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_transactions,
    SUM(qty) AS total_quantity,
    SUM(revenue) AS total_revenue,
    SUM(cogs) AS total_cogs,
    SUM(gross_profit) AS total_gross_profit,

    SUM(gross_profit) /
        NULLIF(
            SUM(CASE WHEN cogs IS NOT NULL THEN revenue END),
            0
        ) * 100 AS gross_margin_percentage

FROM analytical_dataset
GROUP BY sales_month
ORDER BY sales_month;


-- 3. DAILY SALES PERFORMANCE
-- Identify the highest and lowest revenue days.

SELECT
    transaction_date,

    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_transactions,
    SUM(qty) AS total_quantity,
    SUM(revenue) AS total_revenue,
    SUM(cogs) AS total_cogs,
    SUM(gross_profit) AS total_gross_profit

FROM analytical_dataset
GROUP BY transaction_date
ORDER BY total_revenue DESC;


-- 4. SALES PERFORMANCE BY OUTLET
-- Compare revenue and profitability across outlets.

SELECT
    outlet_id,
    outlet_name,
    city,
    region,

    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_transactions,
    SUM(qty) AS total_quantity,
    SUM(revenue) AS total_revenue,

    SUM(revenue) /
        NULLIF(
            (SELECT SUM(revenue) FROM analytical_dataset),
            0
        ) * 100 AS revenue_contribution_percentage,

    SUM(cogs) AS total_cogs,
    SUM(gross_profit) AS total_gross_profit,

    SUM(gross_profit) /
        NULLIF(
            SUM(CASE WHEN cogs IS NOT NULL THEN revenue END),
            0
        ) * 100 AS gross_margin_percentage

FROM analytical_dataset
GROUP BY
    outlet_id,
    outlet_name,
    city,
    region
ORDER BY total_revenue DESC;


-- 5. SALES PERFORMANCE BY CATEGORY
-- Compare category contribution and profitability.

SELECT
    category,

    COUNT(*) AS total_transactions,
    SUM(qty) AS total_quantity,
    SUM(revenue) AS total_revenue,

    SUM(revenue) /
        NULLIF(
            (SELECT SUM(revenue) FROM analytical_dataset),
            0
        ) * 100 AS revenue_contribution_percentage,

    SUM(cogs) AS total_cogs,
    SUM(gross_profit) AS total_gross_profit,

    SUM(gross_profit) /
        NULLIF(
            SUM(CASE WHEN cogs IS NOT NULL THEN revenue END),
            0
        ) * 100 AS gross_margin_percentage

FROM analytical_dataset
GROUP BY category
ORDER BY total_revenue DESC;


-- 6. TOP 10 MENUS BY REVENUE
-- Identify the menu items contributing the most revenue.

SELECT
    menu_id,
    menu_name,
    category,

    COUNT(*) AS total_transactions,
    SUM(qty) AS total_quantity,
    SUM(revenue) AS total_revenue,

    SUM(revenue) /
        NULLIF(
            (SELECT SUM(revenue) FROM analytical_dataset),
            0
        ) * 100 AS revenue_contribution_percentage

FROM analytical_dataset
GROUP BY
    menu_id,
    menu_name,
    category
ORDER BY total_revenue DESC
LIMIT 10;


-- 7. TOP 10 MENUS BY QUANTITY SOLD
-- Identify the most frequently purchased menu items.

SELECT
    menu_id,
    menu_name,
    category,

    SUM(qty) AS total_quantity,
    COUNT(*) AS total_transactions,
    SUM(revenue) AS total_revenue

FROM analytical_dataset
GROUP BY
    menu_id,
    menu_name,
    category
ORDER BY total_quantity DESC
LIMIT 10;


-- 8. TOP 10 MENUS BY GROSS PROFIT
-- Identify menu items generating the highest gross profit.
-- Menus without COGS are excluded from this ranking.

SELECT
    menu_id,
    menu_name,
    category,

    COUNT(*) AS transactions_with_cogs,
    SUM(qty) AS total_quantity,
    SUM(revenue) AS revenue_with_cogs,
    SUM(cogs) AS total_cogs,
    SUM(gross_profit) AS total_gross_profit,

    SUM(gross_profit) /
        NULLIF(SUM(revenue), 0) * 100
        AS gross_margin_percentage

FROM analytical_dataset
WHERE cogs IS NOT NULL
GROUP BY
    menu_id,
    menu_name,
    category
ORDER BY total_gross_profit DESC
LIMIT 10;


-- 9. MENU PROFITABILITY
-- Compare gross margin across menu items.
-- Only menus with available COGS are included.

SELECT
    menu_id,
    menu_name,
    category,

    COUNT(*) AS transactions_with_cogs,
    SUM(revenue) AS revenue_with_cogs,
    SUM(cogs) AS total_cogs,
    SUM(gross_profit) AS total_gross_profit,

    SUM(gross_profit) /
        NULLIF(SUM(revenue), 0) * 100
        AS gross_margin_percentage

FROM analytical_dataset
WHERE cogs IS NOT NULL
GROUP BY
    menu_id,
    menu_name,
    category
HAVING SUM(revenue) > 0
ORDER BY gross_margin_percentage DESC;


-- 10. COGS COVERAGE BY MENU
-- Identify menu items with missing recipe-based COGS.

SELECT
    menu_id,
    menu_name,
    category,

    COUNT(*) AS total_transactions,

    COUNT(*) FILTER (
        WHERE cogs IS NOT NULL
    ) AS transactions_with_cogs,

    COUNT(*) FILTER (
        WHERE cogs IS NULL
    ) AS transactions_without_cogs,

    SUM(revenue) AS total_revenue

FROM analytical_dataset
GROUP BY
    menu_id,
    menu_name,
    category
HAVING COUNT(*) FILTER (
    WHERE cogs IS NULL
) > 0
ORDER BY transactions_without_cogs DESC;


-- 11. SALES PERFORMANCE BY DAY OF WEEK
-- Identify differences in sales across weekdays.

SELECT
    EXTRACT(DOW FROM transaction_date) AS day_number,
    STRFTIME(transaction_date, '%A') AS day_name,

    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_transactions,
    SUM(qty) AS total_quantity,
    SUM(revenue) AS total_revenue,

    AVG(revenue) AS average_revenue_per_transaction

FROM analytical_dataset
GROUP BY
    day_number,
    day_name
ORDER BY day_number;


-- 12. SALES PERFORMANCE BY HOUR
-- Identify the hours with the highest sales activity.

SELECT
    EXTRACT(HOUR FROM transaction_datetime) AS transaction_hour,

    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_transactions,
    SUM(qty) AS total_quantity,
    SUM(revenue) AS total_revenue

FROM analytical_dataset
GROUP BY transaction_hour
ORDER BY transaction_hour;


-- 13. OUTLET DATA QUALITY IMPACT
-- Quantify sales transactions with unknown outlet information.

SELECT
    outlet_status,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(revenue) AS total_revenue

FROM analytical_dataset
GROUP BY outlet_status
ORDER BY total_transactions DESC;


-- ==========================================
-- SSB TECHNICAL ASSESSMENT
-- TASK 7: EXPORT DATA FOR LOOKER STUDIO
-- ==========================================

COPY (
    SELECT *
    FROM analytical_dataset
    ORDER BY transaction_datetime
)
TO 'output/analytical_dataset.csv'
(FORMAT CSV, HEADER, DELIMITER ',');

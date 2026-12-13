
-- ============================================================
-- SSB TECHNICAL ASSESSMENT
-- 05. ANALYTICAL DATASET
-- ============================================================
-- Purpose:
-- Combine cleaned sales, outlet, menu, and profitability data
-- into a single analytical dataset.
--
-- Grain:
-- One row per sales transaction line (sales_id).
--
-- Important assumptions:
-- 1. Only valid transactions from sales_analysis are included.
-- 2. Transactions without outlet_id are retained as Unknown Outlet.
-- 3. Transactions without recipe-based COGS are retained.
-- 4. Missing COGS, GP, and GM are represented as NULL,
--    not zero.
-- 5. GM aggregation uses revenue from transactions with COGS.
-- ============================================================


-- 1. CREATE FINAL ANALYTICAL DATASET
CREATE OR REPLACE TABLE analytical_dataset AS
SELECT
    s.sales_id,
    s.order_id,
    s.transaction_datetime,
    CAST(s.transaction_datetime AS DATE) AS transaction_date,

    -- Outlet information
    s.outlet_id,
    COALESCE(o.outlet_name, 'Unknown Outlet') AS outlet_name,
    COALESCE(o.city, 'Unknown City') AS city,
    COALESCE(o.region, 'Unknown Region') AS region,

    -- Menu information
    s.menu_id,
    m.menu_name,
    m.category,

    -- Sales information
    s.qty,
    s.unit_price,
    s.discount_amount,
    s.total_amount AS revenue,

    -- Profitability information
    p.cogs,
    p.gross_profit,
    p.gross_margin,

    -- COGS availability
    CASE
        WHEN p.sales_id IS NULL THEN 'COGS Unavailable'
        ELSE 'COGS Available'
    END AS cogs_status,

    -- Outlet data quality status
    s.outlet_status

FROM sales_analysis s

LEFT JOIN outlet o
    ON CAST(s.outlet_id AS BIGINT) = o.outlet_id

LEFT JOIN menu m
    ON s.menu_id = m.menu_id

LEFT JOIN sales_profitability p
    ON s.sales_id = p.sales_id;


-- 2. CHECK DATASET SUMMARY
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT sales_id) AS unique_sales,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity,
    SUM(revenue) AS total_revenue
FROM analytical_dataset;


-- 3. CHECK COGS AVAILABILITY
SELECT
    cogs_status,
    COUNT(*) AS total_transactions,
    SUM(revenue) AS total_revenue
FROM analytical_dataset
GROUP BY cogs_status
ORDER BY cogs_status;


-- 4. CHECK TRANSACTIONS WITH UNKNOWN OUTLET
SELECT
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(revenue) AS total_revenue
FROM analytical_dataset
WHERE outlet_id IS NULL;


-- 5. DAILY SALES AND PROFITABILITY
SELECT
    transaction_date,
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
GROUP BY transaction_date
ORDER BY transaction_date;


-- 6. SALES AND PROFITABILITY BY OUTLET
SELECT
    outlet_id,
    outlet_name,
    city,
    region,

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
GROUP BY
    outlet_id,
    outlet_name,
    city,
    region
ORDER BY total_revenue DESC;


-- 7. SALES AND PROFITABILITY BY MENU
SELECT
    menu_id,
    menu_name,
    category,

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
GROUP BY
    menu_id,
    menu_name,
    category
ORDER BY total_revenue DESC;


-- 8. SALES AND PROFITABILITY BY CATEGORY
SELECT
    category,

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
GROUP BY category
ORDER BY total_revenue DESC;


-- 9. FINAL DATA QUALITY CHECK
SELECT
    COUNT(*) AS total_rows,

    COUNT(*) FILTER (
        WHERE sales_id IS NULL
    ) AS missing_sales_id,

    COUNT(*) FILTER (
        WHERE transaction_date IS NULL
    ) AS missing_date,

    COUNT(*) FILTER (
        WHERE menu_name IS NULL
    ) AS missing_menu_name,

    COUNT(*) FILTER (
        WHERE category IS NULL
    ) AS missing_category,

    COUNT(*) FILTER (
        WHERE outlet_id IS NULL
    ) AS missing_outlet_id,

    COUNT(*) FILTER (
        WHERE cogs IS NULL
    ) AS missing_cogs

FROM analytical_dataset;


-- 10. CHECK UNKNOWN OUTLET TRANSACTIONS
-- Inspect the actual order IDs to verify the number of orders.
SELECT
    sales_id,
    order_id,
    transaction_datetime,
    menu_id,
    menu_name,
    revenue
FROM analytical_dataset
WHERE outlet_id IS NULL
ORDER BY transaction_datetime;


-- 11. CHECK FINAL REVENUE RECONCILIATION
SELECT
    (SELECT COUNT(*) FROM sales_analysis)
        AS sales_analysis_rows,

    (SELECT COUNT(*) FROM analytical_dataset)
        AS analytical_dataset_rows,

    (SELECT SUM(total_amount) FROM sales_analysis)
        AS sales_analysis_revenue,

    (SELECT SUM(revenue) FROM analytical_dataset)
        AS analytical_dataset_revenue;

SELECT
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT sales_id) AS unique_sales,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity,
    SUM(revenue) AS total_revenue,
    SUM(gross_profit) AS total_gross_profit,
    SUM(gross_profit) /
        NULLIF(SUM(CASE
            WHEN cogs IS NOT NULL THEN revenue
        END), 0) * 100 AS gross_margin
FROM analytical_dataset;
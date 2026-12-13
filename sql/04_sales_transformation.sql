
-- ============================================================
-- 04. SALES TRANSFORMATION
-- Purpose:
-- Calculate COGS, Gross Profit, Gross Margin,
-- and analyze sales performance.
-- ============================================================


-- 1. Calculate COGS for Each Sales Transaction
-- COGS = SUM(qty * quantity_needed * price_per_unit)
-- Only transactions with available recipe data are included.

CREATE OR REPLACE TABLE sales_cogs AS
SELECT
    s.sales_id,
    s.order_id,
    s.transaction_datetime,
    s.outlet_id,
    s.menu_id,
    s.qty,
    s.total_amount AS revenue,

    SUM(
        s.qty * r.quantity_needed * i.price_per_unit
    ) AS cogs

FROM sales_analysis s

INNER JOIN recipe r
    ON s.menu_id = r.menu_id

INNER JOIN ingredient i
    ON r.ingredient_id = i.ingredient_id

GROUP BY
    s.sales_id,
    s.order_id,
    s.transaction_datetime,
    s.outlet_id,
    s.menu_id,
    s.qty,
    s.total_amount;


-- 2. Check Transactions with COGS

SELECT
    COUNT(*) AS transactions_with_cogs,
    COUNT(DISTINCT order_id) AS orders_with_cogs,
    SUM(revenue) AS revenue_with_cogs,
    SUM(cogs) AS total_cogs

FROM sales_cogs;


-- 3. Identify Transactions Without COGS
-- These transactions belong to menus without recipe records.

SELECT
    s.menu_id,
    m.menu_name,
    COUNT(*) AS total_transactions,
    SUM(s.qty) AS total_qty,
    SUM(s.total_amount) AS total_revenue

FROM sales_analysis s

LEFT JOIN sales_cogs c
    ON s.sales_id = c.sales_id

LEFT JOIN menu m
    ON s.menu_id = m.menu_id

WHERE c.sales_id IS NULL

GROUP BY
    s.menu_id,
    m.menu_name

ORDER BY total_transactions DESC;


-- 4. Calculate Gross Profit and Gross Margin
-- GP = Revenue - COGS
-- GM = (GP / Revenue) * 100

CREATE OR REPLACE TABLE sales_profitability AS
SELECT
    sales_id,
    order_id,
    transaction_datetime,
    outlet_id,
    menu_id,
    qty,
    revenue,
    cogs,

    revenue - cogs AS gross_profit,

    CASE
        WHEN revenue <> 0
        THEN (revenue - cogs) / revenue * 100
        ELSE NULL
    END AS gross_margin

FROM sales_cogs;


-- 5. Check Overall Sales Profitability

SELECT
    COUNT(*) AS total_transactions,
    SUM(revenue) AS total_revenue,
    SUM(cogs) AS total_cogs,
    SUM(gross_profit) AS total_gross_profit,

    SUM(gross_profit)
        / NULLIF(SUM(revenue), 0) * 100
        AS gross_margin_percentage

FROM sales_profitability;


-- 6. Sales and Profitability by Outlet
-- Keep all valid sales transactions, including those
-- without available COGS or identifiable outlet information.

SELECT
    o.outlet_id,
    COALESCE(o.outlet_name, 'Unknown Outlet') AS outlet_name,
    o.city,
    COALESCE(o.city, 'Unknown City') AS city,

    COUNT(DISTINCT s.order_id) AS total_orders,
    COUNT(*) AS total_transactions,
    SUM(s.qty) AS total_quantity,

    SUM(s.total_amount) AS total_revenue,
    SUM(p.cogs) AS total_cogs,
    SUM(p.gross_profit) AS gross_profit,

    SUM(p.gross_profit)
        / NULLIF(SUM(p.revenue), 0) * 100
        AS gross_margin_percentage

FROM sales_analysis s

LEFT JOIN outlet o
    ON CAST(s.outlet_id AS BIGINT) = o.outlet_id

LEFT JOIN sales_profitability p
    ON s.sales_id = p.sales_id

GROUP BY
    o.outlet_id,
    o.outlet_name,
    o.city

ORDER BY total_revenue DESC;


-- 7. Identify Transactions with Unidentified Outlet

SELECT
    sales_id,
    order_id,
    transaction_datetime,
    outlet_id,
    menu_id,
    qty,
    total_amount

FROM sales_analysis

WHERE outlet_id IS NULL

ORDER BY transaction_datetime;


-- 8. Check COGS Availability for Transactions
-- with Unidentified Outlet

SELECT
    COUNT(*) AS total_transactions,
    COUNT(c.sales_id) AS transactions_with_cogs,
    SUM(s.total_amount) AS total_revenue,
    SUM(c.cogs) AS total_cogs

FROM sales_analysis s

LEFT JOIN sales_cogs c
    ON s.sales_id = c.sales_id

WHERE s.outlet_id IS NULL;


-- 9. Identify NULL Outlet Transactions Without COGS

SELECT
    s.sales_id,
    s.order_id,
    s.transaction_datetime,
    s.menu_id,
    s.qty,
    s.total_amount

FROM sales_analysis s

LEFT JOIN sales_cogs c
    ON s.sales_id = c.sales_id

WHERE s.outlet_id IS NULL
  AND c.sales_id IS NULL

ORDER BY s.transaction_datetime;

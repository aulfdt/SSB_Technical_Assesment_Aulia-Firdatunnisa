-- 1. Create transaction table without duplicate
CREATE OR REPLACE TABLE sales_deduplicated AS
SELECT DISTINCT *
FROM sales;

-- 2. Create transaction_valid table baseod on menu reference
CREATE OR REPLACE TABLE sales_valid AS
SELECT  s.*
FROM sales_deduplicated s
INNER JOIN menu m
    ON s.menu_id = m.menu_id;

-- 3. Create transaction table with data quality marker
CREATE OR REPLACE TABLE sales_clean AS
SELECT *,
    CASE
        WHEN qty <= 0 THEN 'INVALID_QTY'
        WHEN total_amount <> (qty * unit_price) - discount_amount
            THEN 'AMOUNT_MISMATCH'
        ELSE 'VALID'
    END AS data_quality_status
FROM sales_valid;

-- number of rows per satge
SELECT 'sales' AS stage, COUNT(*) AS total_rows FROM sales
UNION ALL
SELECT 'sales_deduplicated', COUNT(*) FROM sales_deduplicated
UNION ALL
SELECT 'sales_valid', COUNT(*) FROM sales_valid
UNION ALL
SELECT 'sales_clean', COUNT(*) FROM sales_clean;

--- check data quality status
SELECT
    data_quality_status,
    COUNT(*) AS total_rows
FROM sales_clean
GROUP BY data_quality_status
ORDER BY total_rows DESC;

--- anomali checking

SELECT
    COUNT(*) AS total_rows,

    SUM(CASE WHEN qty <= 0
        THEN 1 ELSE 0 END) AS invalid_qty,

    SUM(CASE WHEN total_amount <>
        (qty * unit_price) - discount_amount
        THEN 1 ELSE 0 END) AS amount_mismatch,

    SUM(CASE WHEN qty <= 0
        AND total_amount <> (qty * unit_price) - discount_amount
        THEN 1 ELSE 0 END) AS both_issues

FROM sales_valid;


-- Create transaction dataset for financial analysis
CREATE OR REPLACE TABLE sales_analysis AS
SELECT *
FROM sales_clean
WHERE data_quality_status = 'VALID';

-- Check the result
SELECT
    COUNT(*) AS total_valid_transactions,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity,
    SUM(total_amount) AS total_revenue
FROM sales_analysis;

-- 4. Handle Missing Outlet ID
-- Retain NULL outlet_id values because no reliable
-- information is available to identify the original outlet.
-- Missing outlet information will be labeled as 'Unknown Outlet'
-- in the analytical output.

CREATE OR REPLACE TABLE sales_clean AS
SELECT
    *,
    CASE
        WHEN qty <= 0 THEN 'INVALID_QTY'
        WHEN total_amount <> (qty * unit_price) - discount_amount
            THEN 'AMOUNT_MISMATCH'
        ELSE 'VALID'
    END AS data_quality_status,

    CASE
        WHEN outlet_id IS NULL THEN 'Unknown Outlet'
        ELSE 'Identified Outlet'
    END AS outlet_status

FROM sales_valid;


-- 3. Create transaction table with data quality markers
CREATE OR REPLACE TABLE sales_clean AS
SELECT
    *,
    CASE
        WHEN qty <= 0 THEN 'INVALID_QTY'
        WHEN total_amount <> (qty * unit_price) - discount_amount
            THEN 'AMOUNT_MISMATCH'
        ELSE 'VALID'
    END AS data_quality_status,

    CASE
        WHEN outlet_id IS NULL THEN 'Unknown Outlet'
        ELSE 'Identified Outlet'
    END AS outlet_status

FROM sales_valid;


-- 4. Check data quality status
SELECT
    data_quality_status,
    COUNT(*) AS total_rows
FROM sales_clean
GROUP BY data_quality_status
ORDER BY total_rows DESC;

-- 5. Check overlapping anomalies
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN qty <= 0 THEN 1 ELSE 0 END) AS invalid_qty,
    SUM(CASE
        WHEN total_amount <> (qty * unit_price) - discount_amount
        THEN 1 ELSE 0
    END) AS amount_mismatch,
    SUM(CASE
        WHEN qty <= 0
         AND total_amount <> (qty * unit_price) - discount_amount
        THEN 1 ELSE 0
    END) AS both_issues
FROM sales_valid;

-- 6. Create transaction dataset for financial analysis
CREATE OR REPLACE TABLE sales_analysis AS
SELECT *
FROM sales_clean
WHERE data_quality_status = 'VALID';


-- 7. Check final analytical dataset
SELECT
    COUNT(*) AS total_valid_transactions,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity,
    SUM(total_amount) AS total_revenue,
    COUNT(*) FILTER (WHERE outlet_id IS NULL) AS unknown_outlet_transactions
FROM sales_analysis;

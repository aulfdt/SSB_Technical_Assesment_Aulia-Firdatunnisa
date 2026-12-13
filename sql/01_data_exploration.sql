-- ==========================================
-- SSB TECHNICAL ASSESSMENT
-- TASK 1: DATA EXPLORATION
-- ==========================================

-- Load source CSV as views
CREATE OR REPLACE VIEW outlet AS
SELECT * FROM read_csv_auto('data/mst_outlet.csv');

CREATE OR REPLACE VIEW menu AS
SELECT * FROM read_csv_auto('data/mst_menu.csv');

CREATE OR REPLACE VIEW ingredient AS
SELECT * FROM read_csv_auto('data/mst_ingredient.csv');

CREATE OR REPLACE VIEW recipe AS
SELECT * FROM read_csv_auto('data/menu_recipe.csv');

CREATE OR REPLACE VIEW price_history AS
SELECT * FROM read_csv_auto('data/menu_price_history.csv');

CREATE OR REPLACE VIEW sales AS
SELECT * FROM read_csv_auto('data/trx_sales.csv');

-- 2. Check total records
SELECT 'outlet' AS table_name, COUNT(*) AS total_rows
FROM outlet

UNION ALL

SELECT 'menu', COUNT(*) FROM menu

UNION ALL

SELECT 'ingredient', COUNT(*) FROM ingredient

UNION ALL

SELECT 'recipe', COUNT(*) FROM recipe

UNION ALL

SELECT 'price_history', COUNT(*) FROM price_history

UNION ALL

SELECT 'sales', COUNT(*) FROM sales;

--- Exploring sales table structure
DESCRIBE sales;

--- 2. Check transaction data
SELECT * FROM sales
LIMIT 10;

--- 3. Check date range
SELECT
    MIN(transaction_datetime) AS first_transaction,
    MAX(transaction_datetime) AS last_transaction
FROM sales;

--- 4. Explore all table structure
DESCRIBE outlet;
DESCRIBE menu;
DESCRIBE ingredient;
DESCRIBE recipe;
DESCRIBE price_history;
DESCRIBE sales;

--- 5. Checking primary key candidates
SELECT
    'outlet' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT outlet_id) AS unique_ids,
    COUNT(outlet_id) AS non_null_ids,
FROM outlet

UNION ALL

SELECT
    'menu',
    COUNT(*),
    COUNT(DISTINCT menu_id),
    COUNT(menu_id),
FROM menu

UNION ALL

SELECT
    'ingredient',
    COUNT(*),
    COUNT(DISTINCT ingredient_id),
    COUNT(ingredient_id),
FROM ingredient

UNION ALL

SELECT
    'sales',
    COUNT(*),
    COUNT(DISTINCT sales_id),
    COUNT(sales_id),
FROM sales;
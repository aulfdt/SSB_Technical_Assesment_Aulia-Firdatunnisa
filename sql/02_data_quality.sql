-- 1. Checking sales_id duplicates
SELECT
    sales_id,
    COUNT(*) AS total_occurrences
FROM sales
GROUP BY sales_id
HAVING COUNT(*) > 1
ORDER BY total_occurrences DESC, sales_id;

-- 2. Inspect duplicated sales records
SELECT *
FROM sales
WHERE sales_id IN (
    SELECT sales_id FROM sales
    GROUP BY sales_id
    HAVING COUNT(*) > 1
)
ORDER BY sales_id;

-- 3. Check sales records with invalid outlet_id
SELECT COUNT(*) AS invalid_outlet
FROM sales s
LEFT JOIN outlet o
    ON CAST(s.outlet_id AS BIGINT) = o.outlet_id
WHERE s.outlet_id IS NOT NULL
  AND o.outlet_id IS NULL;

-- 4. Check sales records with invalid menu_id
SELECT COUNT(*) AS invalid_menu
FROM sales s
LEFT JOIN menu m
    ON s.menu_id = m.menu_id
WHERE m.menu_id IS NULL;

-- 5. Check invalid menu_id in recipe
SELECT COUNT(*) AS invalid_menu_in_recipe
FROM recipe r
LEFT JOIN menu m
    ON r.menu_id = m.menu_id
WHERE m.menu_id IS NULL;

-- 6. Check invalid ingredient_id in recipe
SELECT COUNT(*) AS invalid_ingredient_in_recipe
FROM recipe r
LEFT JOIN ingredient i
    ON r.ingredient_id = i.ingredient_id
WHERE i.ingredient_id IS NULL;

-- 7. Check invalid menu_id in price_history
SELECT COUNT(*) AS invalid_menu_id_in_price_history
FROM price_history ph
LEFT JOIN menu m
    ON ph.menu_id = m.menu_id
WHERE m.menu_id IS NULL;

-- 8. Check duplicate menu-ingredient combinations
SELECT
    menu_id,
    ingredient_id,
    COUNT(*) AS total_occurrences
FROM recipe
GROUP BY
    menu_id,
    ingredient_id
HAVING COUNT(*) > 1
ORDER BY
    menu_id,
    ingredient_id;


-- 9. Missing value checking in sales
SELECT
    COUNT(*) FILTER (WHERE sales_id IS NULL) AS missing_sales_id,
    COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order_id,
    COUNT(*) FILTER (WHERE transaction_datetime IS NULL) AS missing_datetime,
    COUNT(*) FILTER (WHERE outlet_id IS NULL) AS missing_outlet_id,
    COUNT(*) FILTER (WHERE menu_id IS NULL) AS missing_menu_id,
    COUNT(*) FILTER (WHERE qty IS NULL) AS missing_qty,
    COUNT(*) FILTER (WHERE unit_price IS NULL) AS missing_unit_price,
    COUNT(*) FILTER (WHERE total_amount IS NULL) AS missing_total_amount
FROM sales;

-- 10. Missing value checking in recip
SELECT 
    COUNT(*) FILTER (WHERE menu_id IS NULL) AS missing_menu_id,
    COUNT(*) FILTER (WHERE ingredient_id IS NULL) AS missing_ingredient_id,
    COUNT(*) FILTER (WHERE quantity_needed IS NULL) AS missing_quantity
FROM recipe;

-- 11. Missing value checking in price_history
SELECT 
    COUNT(*) FILTER (WHERE price_history_id IS NULL) AS missing_price_history_id,
    COUNT(*) FILTER (WHERE menu_id IS NULL) AS missing_menu_id,
    COUNT(*) FILTER (WHERE effective_from IS NULL) AS missing_effective_from, 
    COUNT(*) FILTER (WHERE selling_price IS NULL) AS missing_Selling_price
FROM price_history;

-- 12. Missing value checking in ingredient
SELECT
    COUNT(*) FILTER (WHERE ingredient_id IS NULL) AS missing_ingredient_id,
    COUNT(*) FILTER (WHERE price_per_unit IS NULL) AS missing_price,
    COUNT(*) FILTER (WHERE ingredient_name IS NULL) AS missing_ingredient_name
FROM ingredient;

-- 13. Check invalid sales quantity
SELECT
    COUNT(*) AS invalid_qty_count
FROM sales
WHERE qty <= 0;

-- 14. Check invalid unit price
SELECT 
    COUNT(*) AS invalid_unit_price_count
FROM sales
WHERE unit_price <= 0;

-- 15. Check negative discount
SELECT
    COUNT(*) AS negative_discount_count
FROM sales
WHERE discount_amount < 0;

-- 16. Check negative total amount
SELECT
    COUNT(*) AS negative_total_amount
FROM sales
WHERE total_amount < 0;

-- 17. Breakdown invalid quantity
SELECT
    qty,
    COUNT(*) AS total_records
FROM sales
WHERE qty <= 0
GROUP BY qty
ORDER BY qty;

-- 18. Check sales amount calculation consistency
SELECT
    sales_id,
    qty,
    unit_price,
    discount_amount,
    total_amount,
    (qty * unit_price) - discount_amount AS expected_amount,
    total_amount - ((qty * unit_price) - discount_amount) AS difference
FROM sales
WHERE ABS(
    total_amount - ((qty * unit_price) - discount_amount)
) > 0.01
ORDER BY sales_id;

-- 19. Count inconsistent sales amounts
SELECT
    COUNT(*) AS inconsistent_records
FROM sales
WHERE ABS(
    total_amount - ((qty * unit_price) - discount_amount)
) > 0.01;

-- 20. Check difference pattern in inconsistent transactions
SELECT
    difference,
    COUNT(*) AS total_records
FROM (
    SELECT
        total_amount - (
            qty * unit_price - discount_amount
        ) AS difference
    FROM sales
    WHERE ABS(
        total_amount - (
            qty * unit_price - discount_amount
        )
    ) > 0.01
) t
GROUP BY difference
ORDER BY total_records DESC, difference;

-- 21. Check sales unit price against historical menu price
SELECT
    s.sales_id,
    s.menu_id,
    s.transaction_datetime,
    s.unit_price,
    ph.selling_price AS historical_price
FROM sales s
LEFT JOIN price_history ph
    ON s.menu_id = ph.menu_id
    AND CAST(s.transaction_datetime AS DATE) >= ph.effective_from
    AND (
        ph.effective_to IS NULL
        OR CAST(s.transaction_datetime AS DATE) <= ph.effective_to
    )
WHERE ph.menu_id IS NULL
   OR s.unit_price <> ph.selling_price
ORDER BY s.sales_id;

-- 22. Check menus without recipes
SELECT
    m.menu_id,
    m.menu_name,
    m.category
FROM menu m
LEFT JOIN recipe r
    ON m.menu_id = r.menu_id
WHERE r.menu_id IS NULL
ORDER BY m.menu_id;

-- 23. Check invalid recipe quantity
SELECT
    menu_id,
    ingredient_id,
    quantity_needed
FROM recipe
WHERE quantity_needed <= 0
ORDER BY menu_id, ingredient_id;

-- 24. Check invalid ingredient prices
SELECT
    ingredient_id,
    ingredient_name,
    unit,
    price_per_unit
FROM ingredient
WHERE price_per_unit <= 0
ORDER BY ingredient_id;

-- 25. Check invalid historical price periods
SELECT
    price_history_id,
    menu_id,
    effective_from,
    effective_to,
    selling_price
FROM price_history
WHERE effective_to < effective_from
ORDER BY menu_id;

-- 26. Check overlapping historical price periods
SELECT
    a.menu_id,
    a.price_history_id AS price_id_1,
    b.price_history_id AS price_id_2,
    a.effective_from AS start_1,
    a.effective_to AS end_1,
    b.effective_from AS start_2,
    b.effective_to AS end_2
FROM price_history a
JOIN price_history b
    ON a.menu_id = b.menu_id
    AND a.price_history_id < b.price_history_id
    AND a.effective_from <= COALESCE(b.effective_to, DATE '9999-12-31')
    AND b.effective_from <= COALESCE(a.effective_to, DATE '9999-12-31')
ORDER BY a.menu_id;

-- 27. Check valid sales without matching historical price
SELECT
    s.sales_id,
    s.menu_id,
    s.transaction_datetime,
    s.unit_price
FROM sales s
JOIN menu m
    ON s.menu_id = m.menu_id
LEFT JOIN price_history ph
    ON s.menu_id = ph.menu_id
    AND CAST(s.transaction_datetime AS DATE) >= ph.effective_from
    AND (
        ph.effective_to IS NULL
        OR CAST(s.transaction_datetime AS DATE) <= ph.effective_to
    )
WHERE ph.menu_id IS NULL
ORDER BY s.sales_id;

-- 28. Count valid menu transactions with price mismatch
SELECT
    COUNT(*) AS price_mismatch_count
FROM sales s
JOIN menu m
    ON s.menu_id = m.menu_id
JOIN price_history ph
    ON s.menu_id = ph.menu_id
    AND CAST(s.transaction_datetime AS DATE) >= ph.effective_from
    AND (
        ph.effective_to IS NULL
        OR CAST(s.transaction_datetime AS DATE) <= ph.effective_to
    )
WHERE s.unit_price <> ph.selling_price;

-- 29. Check duplicate order_id and line_id combinations
SELECT
    order_id,
    line_id,
    COUNT(*) AS total_records
FROM sales
GROUP BY
    order_id,
    line_id
HAVING COUNT(*) > 1
ORDER BY total_records DESC;

-- 30. Inspect duplicated order_id and line_id
SELECT *
FROM sales
WHERE (order_id, line_id) IN (
    SELECT
        order_id,
        line_id
    FROM sales
    GROUP BY
        order_id,
        line_id
    HAVING COUNT(*) > 1
)
ORDER BY order_id, line_id, sales_id;

-- 31. Check invalid line_id
SELECT
    COUNT(*) AS invalid_line_id
FROM sales
WHERE line_id IS NULL
   OR line_id <= 0;
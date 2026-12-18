-- Baseline: forecast = sales of the same store and dept 364 days earlier
-- Validation window = dates on or after 2012-08-03 (last 13 weeks)
SELECT cur.store,
       cur.dept,
       cur.sale_date,
       cur.is_holiday,
       cur.weekly_sales  AS actual,
       prev.weekly_sales AS baseline_forecast
FROM sales cur
LEFT JOIN sales prev
       ON prev.store = cur.store
      AND prev.dept = cur.dept
      AND prev.sale_date = cur.sale_date - 364
WHERE cur.sale_date >= '2012-08-03'
ORDER BY cur.store, cur.dept, cur.sale_date
LIMIT 20;

-- Check: validation rows and rows that have a baseline forecast
-- Expect 38530 and 37590
SELECT COUNT(*)                  AS validation_rows,
       COUNT(prev.weekly_sales)  AS rows_with_baseline
FROM sales cur
LEFT JOIN sales prev
       ON prev.store = cur.store
      AND prev.dept = cur.dept
      AND prev.sale_date = cur.sale_date - 364
WHERE cur.sale_date >= '2012-08-03';
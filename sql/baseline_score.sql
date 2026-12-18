-- Score the baseline on series with at least 52 weeks of history before the cutoff
-- Expect: rows_scored 37442, mae 1716.90, wmae 1743.56
WITH hist AS (
    SELECT store, dept
    FROM sales
    WHERE sale_date < '2012-08-03'
    GROUP BY store, dept
    HAVING COUNT(*) >= 52
),
scored AS (
    SELECT cur.is_holiday,
           ABS(cur.weekly_sales - prev.weekly_sales) AS err
    FROM sales cur
    JOIN sales prev
      ON prev.store = cur.store
     AND prev.dept = cur.dept
     AND prev.sale_date = cur.sale_date - 364
    JOIN hist h
      ON h.store = cur.store AND h.dept = cur.dept
    WHERE cur.sale_date >= '2012-08-03'
)
SELECT COUNT(*) AS rows_scored,
       ROUND(AVG(err), 2) AS mae,
       ROUND(SUM(err * CASE WHEN is_holiday THEN 5 ELSE 1 END)
             / SUM(CASE WHEN is_holiday THEN 5 ELSE 1 END), 2) AS wmae
FROM scored;

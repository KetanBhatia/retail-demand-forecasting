WITH hist AS (
    SELECT store, dept
    FROM sales
    WHERE sale_date < '2012-08-03'
    GROUP BY store, dept
    HAVING COUNT(*) >= 52
),
scored AS (
    SELECT cur.dept,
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
SELECT dept,
       COUNT(*) AS rows_scored,
       ROUND(AVG(err), 2) AS baseline_mae,
       ROUND(100.0 * SUM(err) / SUM(SUM(err)) OVER (), 1) AS pct_of_total_error,
       RANK() OVER (ORDER BY SUM(err) DESC) AS error_rank
FROM scored
GROUP BY dept
ORDER BY error_rank
LIMIT 10;

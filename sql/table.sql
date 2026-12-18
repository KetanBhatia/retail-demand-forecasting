-- Create the sales table (database: retail_forecast)
DROP TABLE IF EXISTS sales;

CREATE TABLE sales (
    store        INT,
    dept         INT,
    sale_date    DATE,
    weekly_sales NUMERIC(12,2),
    is_holiday   BOOLEAN
);

-- Load train.csv with the pgAdmin Import/Export tool
-- (right-click sales > Import/Export Data > header ON, delimiter comma).

-- Check: expect 421570 rows, 45 stores, 81 departments, 143 dates
SELECT COUNT(*)                  AS total_rows,
       COUNT(DISTINCT store)     AS stores,
       COUNT(DISTINCT dept)      AS departments,
       COUNT(DISTINCT sale_date) AS weeks
FROM sales;
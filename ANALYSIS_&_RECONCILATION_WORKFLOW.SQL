--WORKFLOW
WITH valid_rows AS(
SELECT
TO_CHAR(DATE, 'YYYY-MM')AS month,
region,
category,
quantity,
unit_price,
unit_cost,
returned
FROM retail_sales_clean
WHERE DATE IS NOT NULL
AND quantity IS NOT NULL
AND unit_price IS NOT NULL
AND unit_cost IS NOT NULL
AND returned IN (0, 1)
),
aggregated AS(
SELECT
month,
region,
category,
SUM(CASE WHEN returned =0 THEN quantity * unit_price ELSE 0 END)AS net_sales,
SUM(CASE WHEN returned =0 THEN quantity * (unit_price - unit_cost)ELSE 0 END)AS gross_profit,
COUNT(*) FILTER(WHERE returned =1)AS returned_orders,
COUNT(*)AS total_valid_orders
FROM valid_rows
GROUP BY month, region, category
)
SELECT 
month, 
region,
category,
ROUND(net_sales, 2)AS net_sales,
ROUND(gross_profit, 2)AS gross_profit,
CASE
   WHEN net_sales = 0 THEN NULL
   ELSE ROUND((gross_profit/net_sales)*100, 2)
END AS margin_pct,
ROUND((returned_orders::numeric/total_valid_orders)*100, 2)AS return_rate
FROM aggregated
ORDER BY month, region, category 
--RECONCILATION
SELECT
COUNT(*)AS total_rows_in_clean,
COUNT(*) FILTER(
WHERE Date IS NOT NULL
AND quantity IS NOT NULL
AND unit_price IS NOT NULL
AND unit_cost IS NOT NULL
AND returned IN (1, 0)
)AS valid_rows_used,

COUNT(*)FILTER(
WHERE Date IS NULL
OR quantity IS NULL
OR unit_price IS NULL
OR unit_cost IS NULL
OR returned NOT IN (0, 1)
OR returned IS NULL
)AS excluded_rows,
ROUND(SUM(CASE WHEN returned =0 THEN quantity * unit_price ELSE 0 END),2)AS net_sales,
ROUND(SUM(CASE WHEN returned =0 THEN quantity * (unit_price - unit_cost)ELSE 0 END),2)AS gross_profit
FROM retail_sales_clean

--NON RETURNED COUNT FROM VALID ROWS
SELECT COUNT(*)AS kept_returned_count
FROM retail_sales_clean
WHERE returned = 0
AND Date IS NOT NULL
AND quantity IS NOT NULL
AND unit_price IS NOT NULL
AND unit_cost IS NOT NULL
--RETURNED_COUNT FROM VALID ROWS
SELECT COUNT(*)AS kept_returned_count
FROM retail_sales_clean
WHERE returned = 1
AND Date IS NOT NULL
AND quantity IS NOT NULL
AND unit_price IS NOT NULL
AND unit_cost IS NOT NULL
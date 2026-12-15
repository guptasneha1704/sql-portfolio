USE WalmartDB;
GO

-- 1. How many rows, stores and departments?
SELECT COUNT(*)              AS total_rows,
       COUNT(DISTINCT Store) AS stores,
       COUNT(DISTINCT Dept)  AS departments
FROM walmart_sales;

-- 2. Date range and number of weeks
SELECT MIN(Date)            AS first_week,
       MAX(Date)            AS last_week,
       COUNT(DISTINCT Date) AS total_weeks
FROM walmart_sales;

-- 3. Preview the first 10 rows
SELECT TOP 10 *
FROM walmart_sales
ORDER BY Store, Dept, Date;

-- 4. Negative sales (returns)
SELECT COUNT(*)          AS negative_rows,
       SUM(Weekly_Sales) AS negative_total
FROM walmart_sales
WHERE Weekly_Sales < 0;

-- 5. Number of holiday vs non-holiday weeks
SELECT IsHoliday, COUNT(DISTINCT Date) AS weeks
FROM walmart_sales
GROUP BY IsHoliday;
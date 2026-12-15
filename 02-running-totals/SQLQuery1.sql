CREATE DATABASE WalmartDB;
GO

USE WalmartDB;
SELECT COUNT(*) AS null_sales
FROM walmart_sales
WHERE Weekly_Sales IS NULL;

Drop table walmart_sales;

USE WalmartDB;
SELECT
    COUNT(*)                                              AS total_rows,
    SUM(CASE WHEN Weekly_Sales IS NULL THEN 1 ELSE 0 END) AS null_sales,
    SUM(CASE WHEN Weekly_Sales < 0     THEN 1 ELSE 0 END) AS negative_rows
FROM walmart_sales;

SELECT TOP 20 Weekly_Sales
FROM walmart_sales
WHERE TRY_CAST(Weekly_Sales AS FLOAT) IS NULL;









USE WalmartDB;
GO

-- 1. Raw table ka naam badlo (sirf agar abhi tak nahi badla)
IF OBJECT_ID('walmart_sales_raw') IS NULL
    EXEC sp_rename 'walmart_sales', 'walmart_sales_raw';
GO

-- 2. Agar galti se koi purani clean table bani ho toh hata do
IF OBJECT_ID('walmart_sales') IS NOT NULL
    DROP TABLE walmart_sales;
GO

-- 3. Sahi data types ke saath clean table banao
SELECT
    Store,
    Dept,
    Date,
    CAST(Weekly_Sales AS DECIMAL(18,2)) AS Weekly_Sales,
    IsHoliday
INTO walmart_sales
FROM walmart_sales_raw;
GO

-- 4. Validation
SELECT
    COUNT(*)                                              AS total_rows,
    SUM(CASE WHEN Weekly_Sales IS NULL THEN 1 ELSE 0 END) AS null_sales,
    SUM(CASE WHEN Weekly_Sales < 0     THEN 1 ELSE 0 END) AS negative_rows
FROM walmart_sales;
GO
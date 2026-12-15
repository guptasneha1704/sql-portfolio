USE WalmartDB;
GO

-- Create a reusable view: one row per store per week
CREATE OR ALTER VIEW vw_store_weekly AS
SELECT
    Store,
    Date AS WeekDate,
    SUM(Weekly_Sales) AS WeeklySales,
    MAX(CAST(IsHoliday AS INT)) AS IsHoliday
FROM walmart_sales
GROUP BY Store, Date;
GO

-- Preview the view
SELECT TOP 10 *
FROM vw_store_weekly
ORDER BY Store, WeekDate;
GO

-- Validation 1: row count (stores x weeks)
SELECT COUNT(*) AS view_rows,
       COUNT(DISTINCT Store) AS stores,
       COUNT(DISTINCT WeekDate) AS weeks
FROM vw_store_weekly;
GO

-- Validation 2: total sales must match the raw table
SELECT
    (SELECT SUM(Weekly_Sales) FROM walmart_sales) AS raw_total,
    (SELECT SUM(WeeklySales)  FROM vw_store_weekly) AS view_total;
GO
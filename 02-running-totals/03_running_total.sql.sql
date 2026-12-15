USE WalmartDB;
GO

-- 1. Running total per store (all-time cumulative sales)
SELECT
    Store,
    WeekDate,
    WeeklySales,
    SUM(WeeklySales) OVER (
        PARTITION BY Store
        ORDER BY WeekDate
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RunningTotal
FROM vw_store_weekly
WHERE Store = 1
ORDER BY WeekDate;
GO

-- 2. Year-to-date (YTD) sales: running total that restarts every year
SELECT
    Store,
    WeekDate,
    WeeklySales,
    SUM(WeeklySales) OVER (
        PARTITION BY Store, YEAR(WeekDate)
        ORDER BY WeekDate
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS YTD_Sales
FROM vw_store_weekly
WHERE Store = 1
ORDER BY WeekDate;
GO

-- 3. Company-wide running total (all 45 stores combined)
SELECT
    WeekDate,
    SUM(WeeklySales) AS CompanyWeeklySales,
    SUM(SUM(WeeklySales)) OVER (
        ORDER BY WeekDate
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS CompanyRunningTotal
FROM vw_store_weekly
GROUP BY WeekDate
ORDER BY WeekDate;
GO
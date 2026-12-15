USE WalmartDB;
GO

-- 1. Week-over-week (WoW) change for Store 1
SELECT
    Store,
    WeekDate,
    WeeklySales,
    LAG(WeeklySales, 1) OVER (PARTITION BY Store ORDER BY WeekDate) AS PrevWeekSales,
    CAST(
        (WeeklySales - LAG(WeeklySales, 1) OVER (PARTITION BY Store ORDER BY WeekDate)) * 100.0
        / NULLIF(LAG(WeeklySales, 1) OVER (PARTITION BY Store ORDER BY WeekDate), 0)
    AS DECIMAL(10,2)) AS WoW_Change_Pct
FROM vw_store_weekly
WHERE Store = 1
ORDER BY WeekDate;
GO

-- 2. Year-over-year (YoY) change: same week last year (52 weeks back)
WITH yoy AS (
    SELECT
        Store,
        WeekDate,
        WeeklySales,
        LAG(WeekDate,    52) OVER (PARTITION BY Store ORDER BY WeekDate) AS LastYearWeek,
        LAG(WeeklySales, 52) OVER (PARTITION BY Store ORDER BY WeekDate) AS LastYearSales
    FROM vw_store_weekly
)
SELECT
    Store,
    WeekDate,
    WeeklySales,
    LastYearWeek,
    LastYearSales,
    CAST((WeeklySales - LastYearSales) * 100.0 / NULLIF(LastYearSales, 0)
         AS DECIMAL(10,2)) AS YoY_Change_Pct
FROM yoy
WHERE Store = 1
  AND LastYearSales IS NOT NULL
ORDER BY WeekDate;
GO

-- 3. LEAD: look one week ahead (next week's sales)
SELECT TOP 10
    Store,
    WeekDate,
    WeeklySales,
    LEAD(WeeklySales, 1) OVER (PARTITION BY Store ORDER BY WeekDate) AS NextWeekSales
FROM vw_store_weekly
WHERE Store = 1
ORDER BY WeekDate;
GO
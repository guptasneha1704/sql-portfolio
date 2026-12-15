USE WalmartDB;
GO

-- 1. Flag large week-over-week swings and classify them
DECLARE @threshold DECIMAL(5,2) = 30.0;   -- flag changes above +/-30%

WITH wow AS (
    SELECT
        Store,
        WeekDate,
        WeeklySales,
        IsHoliday,
        LAG(WeeklySales) OVER (PARTITION BY Store ORDER BY WeekDate) AS PrevWeekSales
    FROM vw_store_weekly
),
flagged AS (
    SELECT *,
           (WeeklySales - PrevWeekSales) * 100.0 / NULLIF(PrevWeekSales, 0) AS WoW_Pct
    FROM wow
    WHERE PrevWeekSales IS NOT NULL
)
SELECT
    Store,
    WeekDate,
    WeeklySales,
    PrevWeekSales,
    CAST(WoW_Pct AS DECIMAL(10,2)) AS WoW_Pct,
    IsHoliday,
    CASE
        WHEN IsHoliday = 1                                THEN 'Explained: holiday week'
        WHEN MONTH(WeekDate) = 12                         THEN 'Explained: December season'
        WHEN MONTH(WeekDate) = 1 AND DAY(WeekDate) <= 14  THEN 'Explained: post-holiday drop'
        ELSE 'Unexplained: investigate'
    END AS Assessment
FROM flagged
WHERE ABS(WoW_Pct) > @threshold
ORDER BY ABS(WoW_Pct) DESC;
GO

-- 2. Summary: how many flagged weeks fall into each category?
DECLARE @threshold DECIMAL(5,2) = 30.0;

WITH wow AS (
    SELECT Store, WeekDate, WeeklySales, IsHoliday,
           LAG(WeeklySales) OVER (PARTITION BY Store ORDER BY WeekDate) AS PrevWeekSales
    FROM vw_store_weekly
),
flagged AS (
    SELECT *,
           (WeeklySales - PrevWeekSales) * 100.0 / NULLIF(PrevWeekSales, 0) AS WoW_Pct
    FROM wow
    WHERE PrevWeekSales IS NOT NULL
)
SELECT
    CASE
        WHEN IsHoliday = 1                                THEN 'Explained: holiday week'
        WHEN MONTH(WeekDate) = 12                         THEN 'Explained: December season'
        WHEN MONTH(WeekDate) = 1 AND DAY(WeekDate) <= 14  THEN 'Explained: post-holiday drop'
        ELSE 'Unexplained: investigate'
    END AS Assessment,
    COUNT(*) AS flagged_weeks
FROM flagged
WHERE ABS(WoW_Pct) > @threshold
GROUP BY
    CASE
        WHEN IsHoliday = 1                                THEN 'Explained: holiday week'
        WHEN MONTH(WeekDate) = 12                         THEN 'Explained: December season'
        WHEN MONTH(WeekDate) = 1 AND DAY(WeekDate) <= 14  THEN 'Explained: post-holiday drop'
        ELSE 'Unexplained: investigate'
    END
ORDER BY flagged_weeks DESC;
GO

-- 3. Returns analysis: which departments have the most negative sales?
SELECT TOP 10
    Dept,
    COUNT(*)          AS negative_weeks,
    SUM(Weekly_Sales) AS total_returns
FROM walmart_sales
WHERE Weekly_Sales < 0
GROUP BY Dept
ORDER BY negative_weeks DESC;
GO

-- 4. Data integrity checks (0 = pass)
SELECT 'Duplicate store-dept-week rows' AS check_name, COUNT(*) AS failed_rows
FROM (
    SELECT Store, Dept, Date
    FROM walmart_sales
    GROUP BY Store, Dept, Date
    HAVING COUNT(*) > 1
) AS dupes

UNION ALL
SELECT 'Missing weeks (gap not equal to 7 days)', COUNT(*)
FROM (
    SELECT DATEDIFF(DAY,
                    LAG(WeekDate) OVER (PARTITION BY Store ORDER BY WeekDate),
                    WeekDate) AS gap_days
    FROM vw_store_weekly
) AS gaps
WHERE gap_days <> 7

UNION ALL
SELECT 'NULL sales values', COUNT(*)
FROM walmart_sales
WHERE Weekly_Sales IS NULL;
GO
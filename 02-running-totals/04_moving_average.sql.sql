USE WalmartDB;
GO

-- 1. 4-week and 12-week moving averages for Store 1
SELECT
    Store,
    WeekDate,
    WeeklySales,
    AVG(WeeklySales) OVER (
        PARTITION BY Store
        ORDER BY WeekDate
        ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
    ) AS MA_4wk,
    AVG(WeeklySales) OVER (
        PARTITION BY Store
        ORDER BY WeekDate
        ROWS BETWEEN 11 PRECEDING AND CURRENT ROW
    ) AS MA_12wk
FROM vw_store_weekly
WHERE Store = 1
ORDER BY WeekDate;
GO

-- 2. Show the moving average only once the 4-week window is complete
SELECT
    Store,
    WeekDate,
    WeeklySales,
    CASE
        WHEN COUNT(*) OVER (PARTITION BY Store ORDER BY WeekDate
                            ROWS BETWEEN 3 PRECEDING AND CURRENT ROW) = 4
        THEN AVG(WeeklySales) OVER (PARTITION BY Store ORDER BY WeekDate
                                    ROWS BETWEEN 3 PRECEDING AND CURRENT ROW)
    END AS MA_4wk_complete
FROM vw_store_weekly
WHERE Store = 1
ORDER BY WeekDate;
GO

-- 3. ROWS vs RANGE on the raw table (each date repeats once per department)
SELECT TOP 10
    Store,
    Dept,
    Date,
    Weekly_Sales,
    SUM(Weekly_Sales) OVER (
        PARTITION BY Store ORDER BY Date
        ROWS  BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_rows,
    SUM(Weekly_Sales) OVER (
        PARTITION BY Store ORDER BY Date
        RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_range
FROM walmart_sales
WHERE Store = 1
ORDER BY Date, Dept;
GO
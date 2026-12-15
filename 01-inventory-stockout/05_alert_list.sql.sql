USE Northwind;
GO
-- =========================================
DECLARE @last_date  DATETIME = (SELECT MAX(OrderDate) FROM Orders);
DECLARE @start_date DATETIME = DATEADD(DAY, -90, @last_date);

WITH demand AS (
    SELECT od.ProductID, SUM(od.Quantity) AS qty_last_90d
    FROM [Order Details] AS od
    JOIN Orders AS o ON od.OrderID = o.OrderID
    WHERE o.OrderDate > @start_date AND o.OrderDate <= @last_date
    GROUP BY od.ProductID
),
cover AS (
    SELECT p.ProductID, p.ProductName, p.UnitsInStock, p.UnitsOnOrder, p.Discontinued,
           CAST(COALESCE(d.qty_last_90d, 0) AS DECIMAL(10,2)) / 90 AS avg_daily_demand,
           p.UnitsInStock / NULLIF(CAST(COALESCE(d.qty_last_90d, 0) AS DECIMAL(10,2)) / 90, 0) AS days_of_cover
    FROM Products AS p
    LEFT JOIN demand AS d ON p.ProductID = d.ProductID
),
status AS (
    SELECT *,
        CASE
            WHEN Discontinued = 1     THEN 'Discontinued'
            WHEN avg_daily_demand = 0 THEN 'No recent demand'
            WHEN UnitsInStock = 0     THEN 'Out of stock'
            WHEN days_of_cover < 14   THEN 'Critical'
            WHEN days_of_cover < 30   THEN 'Watch'
            ELSE 'Healthy'
        END AS stock_status
    FROM cover
)
SELECT stock_status, COUNT(*) AS products
FROM status
GROUP BY stock_status
ORDER BY products DESC;
GO

-- =========================================
-- PART 2: ALERT LIST - inhe abhi reorder karo
-- =========================================
DECLARE @last_date  DATETIME = (SELECT MAX(OrderDate) FROM Orders);
DECLARE @start_date DATETIME = DATEADD(DAY, -90, @last_date);

WITH demand AS (
    SELECT od.ProductID, SUM(od.Quantity) AS qty_last_90d
    FROM [Order Details] AS od
    JOIN Orders AS o ON od.OrderID = o.OrderID
    WHERE o.OrderDate > @start_date AND o.OrderDate <= @last_date
    GROUP BY od.ProductID
),
cover AS (
    SELECT p.ProductID, p.ProductName, p.UnitsInStock, p.UnitsOnOrder, p.Discontinued,
           CAST(COALESCE(d.qty_last_90d, 0) AS DECIMAL(10,2)) / 90 AS avg_daily_demand,
           p.UnitsInStock / NULLIF(CAST(COALESCE(d.qty_last_90d, 0) AS DECIMAL(10,2)) / 90, 0) AS days_of_cover
    FROM Products AS p
    LEFT JOIN demand AS d ON p.ProductID = d.ProductID
),
status AS (
    SELECT *,
        CASE
            WHEN Discontinued = 1     THEN 'Discontinued'
            WHEN avg_daily_demand = 0 THEN 'No recent demand'
            WHEN UnitsInStock = 0     THEN 'Out of stock'
            WHEN days_of_cover < 14   THEN 'Critical'
            WHEN days_of_cover < 30   THEN 'Watch'
            ELSE 'Healthy'
        END AS stock_status
    FROM cover
)
SELECT ProductID, ProductName, UnitsInStock, UnitsOnOrder,
       CAST(avg_daily_demand AS DECIMAL(10,2)) AS avg_daily_demand,
       CAST(days_of_cover    AS DECIMAL(10,1)) AS days_of_cover,
       stock_status
FROM status
WHERE stock_status IN ('Out of stock', 'Critical')
  AND UnitsOnOrder = 0
ORDER BY days_of_cover;
GO
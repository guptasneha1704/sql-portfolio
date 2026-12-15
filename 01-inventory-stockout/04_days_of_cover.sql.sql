USE Northwind;

DECLARE @last_date  DATETIME = (SELECT MAX(OrderDate) FROM Orders);
DECLARE @start_date DATETIME = DATEADD(DAY, -90, @last_date);

-- Step A: demand per product (only products that sold)
WITH demand AS (
    SELECT od.ProductID,
           SUM(od.Quantity) AS qty_last_90d
    FROM [Order Details] AS od
    JOIN Orders AS o ON od.OrderID = o.OrderID
    WHERE o.OrderDate >  @start_date
      AND o.OrderDate <= @last_date
    GROUP BY od.ProductID
)
-- Step B: start from ALL products, attach demand where it exists
SELECT
    p.ProductID,
    p.ProductName,
    p.UnitsInStock,
    p.UnitsOnOrder,
    p.Discontinued,
    COALESCE(d.qty_last_90d, 0) AS qty_last_90d,
    CAST(COALESCE(d.qty_last_90d, 0) AS DECIMAL(10,2)) / 90 AS avg_daily_demand,
    p.UnitsInStock
      / NULLIF(CAST(COALESCE(d.qty_last_90d, 0) AS DECIMAL(10,2)) / 90, 0) AS days_of_cover
FROM Products AS p
LEFT JOIN demand AS d ON p.ProductID = d.ProductID
ORDER BY days_of_cover;
GO


-- =========================================
-- Practice: products with NO sales in last 90 days
-- =========================================

-- Tareeka 1: LEFT JOIN + IS NULL
DECLARE @last_date  DATETIME = (SELECT MAX(OrderDate) FROM Orders);
DECLARE @start_date DATETIME = DATEADD(DAY, -90, @last_date);

WITH demand AS (
    SELECT od.ProductID, SUM(od.Quantity) AS qty_last_90d
    FROM [Order Details] AS od
    JOIN Orders AS o ON od.OrderID = o.OrderID
    WHERE o.OrderDate > @start_date AND o.OrderDate <= @last_date
    GROUP BY od.ProductID
)
SELECT p.ProductID, p.ProductName, p.UnitsInStock, p.Discontinued
FROM Products AS p
LEFT JOIN demand AS d ON p.ProductID = d.ProductID
WHERE d.ProductID IS NULL;
GO

-- Tareeka 2: NOT EXISTS
DECLARE @last_date  DATETIME = (SELECT MAX(OrderDate) FROM Orders);
DECLARE @start_date DATETIME = DATEADD(DAY, -90, @last_date);

SELECT p.ProductID, p.ProductName, p.UnitsInStock, p.Discontinued
FROM Products AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM [Order Details] AS od
    JOIN Orders AS o ON od.OrderID = o.OrderID
    WHERE od.ProductID = p.ProductID
      AND o.OrderDate > @start_date
      AND o.OrderDate <= @last_date
);
GO
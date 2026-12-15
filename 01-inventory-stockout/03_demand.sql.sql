USE Northwind;

--  last order date and 90 days before it
DECLARE @last_date  DATETIME = (SELECT MAX(OrderDate) FROM Orders);
DECLARE @start_date DATETIME = DATEADD(DAY, -90, @last_date);

SELECT @start_date AS window_start, @last_date AS window_end;

-- Average daily demand per product in the last 90 days
SELECT
    p.ProductID,
    p.ProductName,
    SUM(od.Quantity) AS qty_last_90d,
    CAST(SUM(od.Quantity) AS DECIMAL(10,2)) / 90 AS avg_daily_demand
FROM [Order Details] AS od
JOIN Orders   AS o ON od.OrderID   = o.OrderID
JOIN Products AS p ON od.ProductID = p.ProductID
WHERE o.OrderDate >  @start_date
  AND o.OrderDate <= @last_date
GROUP BY p.ProductID, p.ProductName
ORDER BY avg_daily_demand DESC;
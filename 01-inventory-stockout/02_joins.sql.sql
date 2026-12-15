USE Northwind;

SELECT TOP 20
    o.OrderID,
    o.OrderDate,
    p.ProductID,
    p.ProductName,
    od.Quantity,
    p.UnitsInStock
FROM [Order Details] AS od
JOIN Orders   AS o ON od.OrderID   = o.OrderID
JOIN Products AS p ON od.ProductID = p.ProductID
ORDER BY o.OrderDate DESC;


SELECT COUNT(*) AS joined_rows
FROM [Order Details] AS od
JOIN Orders   AS o ON od.OrderID   = o.OrderID
JOIN Products AS p ON od.ProductID = p.ProductID;


SELECT TOP 10
    p.ProductID,
    p.ProductName,
    SUM(od.Quantity) AS total_qty_sold
FROM [Order Details] AS od
JOIN Products AS p ON od.ProductID = p.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY total_qty_sold DESC;
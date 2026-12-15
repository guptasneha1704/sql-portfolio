USE Northwind;
GO

SELECT 'Shipped before ordered' AS check_name, COUNT(*) AS failed_rows
FROM Orders
WHERE ShippedDate < OrderDate

UNION ALL
SELECT 'Required date before order date', COUNT(*)
FROM Orders
WHERE RequiredDate < OrderDate

UNION ALL
SELECT 'Zero or negative quantity', COUNT(*)
FROM [Order Details]
WHERE Quantity <= 0

UNION ALL
SELECT 'Discount outside 0-100%', COUNT(*)
FROM [Order Details]
WHERE Discount < 0 OR Discount > 1

UNION ALL
SELECT 'Order line without a valid order', COUNT(*)
FROM [Order Details] AS od
WHERE NOT EXISTS (SELECT 1 FROM Orders AS o WHERE o.OrderID = od.OrderID)

UNION ALL
SELECT 'Orders not yet shipped', COUNT(*)
FROM Orders
WHERE ShippedDate IS NULL;
GO
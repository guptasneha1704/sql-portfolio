USE Northwind;


SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;


SELECT 'Products' AS table_name, COUNT(*) AS row_count FROM Products
UNION ALL
SELECT 'Orders', COUNT(*) FROM Orders
UNION ALL
SELECT 'Order Details', COUNT(*) FROM [Order Details];

SELECT MIN(OrderDate) AS first_order,
       MAX(OrderDate) AS last_order
FROM Orders;

SELECT TOP 10 ProductID, ProductName, UnitsInStock,
       UnitsOnOrder, ReorderLevel, Discontinued
FROM Products;
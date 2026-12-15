USE Northwind;
GO

-- Part A: Each employee with their manager (self-join)
SELECT
    e.EmployeeID,
    e.FirstName + ' ' + e.LastName AS employee,
    e.Title,
    m.FirstName + ' ' + m.LastName AS manager
FROM Employees AS e
LEFT JOIN Employees AS m ON e.ReportsTo = m.EmployeeID
ORDER BY e.EmployeeID;
GO

-- Part B: Full hierarchy with level and reporting path
WITH hierarchy AS (
    -- 1) Anchor: the top boss (no manager)
    SELECT
        EmployeeID,
        FirstName + ' ' + LastName AS employee,
        Title,
        ReportsTo,
        1 AS level,
        CAST(FirstName + ' ' + LastName AS NVARCHAR(MAX)) AS reporting_path
    FROM Employees
    WHERE ReportsTo IS NULL

    UNION ALL

    -- 2) Recursive: people who report to someone already in the hierarchy
    SELECT
        e.EmployeeID,
        e.FirstName + ' ' + e.LastName,
        e.Title,
        e.ReportsTo,
        h.level + 1,
        h.reporting_path + ' > ' + e.FirstName + ' ' + e.LastName
    FROM Employees AS e
    JOIN hierarchy AS h ON e.ReportsTo = h.EmployeeID
)
SELECT EmployeeID, employee, Title, level, reporting_path
FROM hierarchy
ORDER BY reporting_path;
GO

-- Part C: Number of direct reports per manager
SELECT
    m.FirstName + ' ' + m.LastName AS manager,
    COUNT(e.EmployeeID) AS direct_reports
FROM Employees AS m
JOIN Employees AS e ON e.ReportsTo = m.EmployeeID
GROUP BY m.FirstName, m.LastName
ORDER BY direct_reports DESC;
GO
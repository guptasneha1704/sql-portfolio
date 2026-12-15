# Project 01: Inventory & Stockout Detection

**Business question:** *Which products are at risk of running out of stock, given recent demand, and which ones need to be reordered now?*

The output is an **alert list an operations team could act on immediately**, supported by data-integrity checks that show the analysis can be trusted.

---

## Dataset

- **Northwind** sample database (Microsoft), loaded into SQL Server
- Source: [microsoft/sql-server-samples: northwind-pubs](https://github.com/microsoft/sql-server-samples/tree/master/samples/databases/northwind-pubs) (`instnwnd.sql`)
- Tables used: `Products` (77 rows), `Orders` (830 rows), `Order Details` (2,155 rows), `Employees`
- Order dates run from **4 July 1996 to 6 May 1998**

---

## Approach

| Step | Script | What it does | SQL concepts |
|---|---|---|---|
| 1 | `01_explore.sql` | Profile tables, row counts and the order date range | `INFORMATION_SCHEMA`, `UNION ALL`, `MIN`/`MAX` |
| 2 | `02_joins.sql` | Join products, order lines and orders; confirm the join does not change row counts | Multi-table `JOIN`, aliases, validation |
| 3 | `03_demand.sql` | Average daily demand per product over the trailing 90 days | Variables, `DATEADD`, `GROUP BY`, decimal casting |
| 4 | `04_days_of_cover.sql` | Days of cover (stock ÷ daily demand) for **all** products, including those with no sales | CTEs, `LEFT JOIN`, `COALESCE`, `NULLIF`, anti-joins (`IS NULL`, `NOT EXISTS`) |
| 5 | `05_alert_list.sql` | Stock status for every product and the final reorder alert list | Chained CTEs, `CASE WHEN` |
| 6 | `06_integrity_checks.sql` | Data-quality checks on dates, quantities, discounts and orphaned rows | Exception summary with `UNION ALL`, `NOT EXISTS` |
| 7 | `07_hierarchy.sql` | Employee reporting hierarchy and span of control | Self-join, recursive CTE |

---

## Key findings

### 1. Demand window anchored to the data, not today's date
The data ends in May 1998, so the 90-day window was anchored to the **latest order date (6 May 1998)** rather than the current date. Using today's date would have returned no orders at all.

### 2. Stock status of all 77 products

| Status | Products |
|---|---|
| Healthy (30+ days of cover) | 29 |
| Critical (under 14 days of cover) | 25 |
| Watch (14–30 days) | 12 |
| Discontinued | 8 |
| No recent demand | 2 |
| Out of stock | 1 |

### 3. Reorder alert list: 15 products
Of the 25 critical products, **10 already had replenishment orders pending**, as did the one out-of-stock product. That leaves **15 products that need to be reordered immediately**. The most urgent:

| Product | Days of cover |
|---|---|
| Uncle Bob's Organic Dried Pears | 3.5 |
| Konbu | 3.8 |
| Camembert Pierrot | 4.4 |

Konbu and Camembert Pierrot are among the **highest-selling products** in the last 90 days, so a stockout here would have the largest revenue impact.

### 4. Dead stock
Three products had **no sales in the last 90 days**. One (Mishi Kobe Niku) is discontinued, but **Genen Shouyu** and **Chocolade** are active products with stock on hand, which means working capital is tied up in inventory that is not moving. Two independent methods (`LEFT JOIN … IS NULL` and `NOT EXISTS`) returned the same three products.

### 5. Data integrity: zero exceptions
Five checks returned **no exceptions**:

| Check | Exceptions |
|---|---|
| Shipped before ordered | 0 |
| Required date before order date | 0 |
| Zero or negative quantity | 0 |
| Discount outside 0–100% | 0 |
| Order line without a valid order | 0 |

**21 orders** were still awaiting shipment (informational, not an error).

### 6. Reporting hierarchy
A recursive CTE mapped the **9 employees across 3 levels**. Andrew Fuller (Vice President, Sales) sits at the top with **5 direct reports**; Steven Buchanan (Sales Manager) manages **3**.

---

## Pitfalls handled

- **Silent row loss:** An inner join dropped the 3 products with no recent sales. A `LEFT JOIN` from `Products` keeps all 77.
- **The LEFT JOIN filter trap:** The date filter sits inside the CTE. Filtering in an outer `WHERE` would have silently turned the `LEFT JOIN` into an `INNER JOIN`.
- **Integer division:** `SUM(Quantity) / 90` truncates in SQL Server, so values are cast to `DECIMAL` first.
- **Divide by zero:** `NULLIF(..., 0)` returns `NULL` (infinite cover) for products with zero demand.
- **CASE order:** Conditions are evaluated top-down, so `Discontinued` is checked first to avoid alerting on products no longer sold.

---

## How to run

1. In SSMS, create the database: `CREATE DATABASE Northwind;`
2. Open `instnwnd.sql`, add `USE Northwind; GO` at the top, and execute it.
3. Run the scripts in this folder in numerical order.

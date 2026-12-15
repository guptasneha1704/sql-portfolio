# SQL Portfolio

A set of business-focused SQL projects written in **T-SQL (Microsoft SQL Server)**. Each project starts from a real business question, works through it in small, commented scripts, and ends with findings and data-integrity checks, the way an analyst would approach the problem at work.

Every project follows the same discipline:

- **Validate before analysing.** Row counts, totals and integrity checks are run at each step, so no data is silently lost or duplicated.
- **Re-runnable scripts.** Scripts can be executed repeatedly without errors.
- **An audit mindset.** Each project includes exception checks that separate explained anomalies from ones that need investigation.

---

## Projects

| # | Project | Dataset | Key SQL concepts | Status |
|---|---|---|---|---|
| 01 | [Inventory & Stockout Detection](01-inventory-stockout/) | Northwind | Multi-table joins, CTEs, LEFT JOIN vs INNER JOIN, `NOT EXISTS` anti-joins, `CASE WHEN`, recursive CTEs | ✅ Complete |
| 02 | [Running Totals & Moving Averages](02-running-totals/) | Walmart Store Sales | Views, window functions, running totals, moving averages, `ROWS` vs `RANGE`, `LAG`/`LEAD`, anomaly flags | ✅ Complete |
| 03 | Top-N Per Group | Spotify Tracks | `ROW_NUMBER`, `RANK`, `DENSE_RANK`, tie handling | ⏳ Planned |
| 04 | Cohort Retention | Olist E-Commerce | Date functions, self-joins, conditional aggregation | ⏳ Planned |
| 05 | Query Optimisation | NYC Taxi Trips | Indexes, execution plans, performance tuning | ⏳ Planned |

---

## Highlights

- **Project 01:** Turned recent demand into an operational alert list of **15 products** to reorder immediately, identified **2 dead-stock products**, and confirmed data reliability with **zero integrity exceptions**.
- **Project 02:** Caught an import tool **silently converting 1,285 negative sales values to NULL**, fixed it, and reduced **222 flagged weekly swings to 13** that genuinely need investigation.

---

## Tools

- Microsoft SQL Server (T-SQL)
- SQL Server Management Studio (SSMS)

## How to use this repository

Each project folder contains its own `README.md` with the dataset source, setup steps and findings. Scripts are numbered and should be run in order.

Raw datasets are **not** stored in this repository; each project README links to the original source.

---

## Author

**Sneha Gupta**: B.Tech Computer Science (Data Science)

[LinkedIn](https://www.linkedin.com/in/sneha-gupta-385a6330b) · [GitHub](https://github.com/guptasneha1704)

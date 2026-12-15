# Project 02: Running Totals & Moving Averages

**Business question:** *Weekly sales are noisy. How do you turn them into a readable trend, and which weekly swings genuinely need investigation?*

This project builds the trend measures a finance team uses every week: cumulative and year-to-date sales, moving averages, and week-over-week and year-over-year change. It finishes with an audit-style review of unusual weeks.

---

## Dataset

- **Walmart Store Sales**: weekly sales by store and department
- Source: [Kaggle: Walmart Recruiting Store Sales Forecasting](https://www.kaggle.com/competitions/walmart-recruiting-store-sales-forecasting/data) (`train.csv`)
- **421,570 rows**, **45 stores**, **81 departments**, **143 weeks** (5 Feb 2010 to 26 Oct 2012)
- The data is **not included** in this repository because the competition rules do not permit redistribution.

---

## Approach

| Step | Script | What it does | SQL concepts |
|---|---|---|---|
| 0 | `00_load_and_validate.sql` | Build a clean, typed table from the raw import and validate that no values were lost | `sp_rename`, `SELECT … INTO`, `CAST`, re-runnable `IF OBJECT_ID` checks |
| 1 | `01_explore.sql` | Profile row counts, stores, departments, date range, returns and holiday weeks | `COUNT(DISTINCT)`, `MIN`/`MAX` |
| 2 | `02_weekly_grain.sql` | Aggregate departments into one row per store per week, saved as a view | `CREATE OR ALTER VIEW`, `GROUP BY` |
| 3 | `03_running_total.sql` | All-time running total, year-to-date sales and a company-wide running total | `SUM() OVER`, `PARTITION BY`, `SUM(SUM()) OVER` |
| 4 | `04_moving_average.sql` | 4-week and 12-week moving averages, a complete-window guard, and ROWS vs RANGE | Window frames, `ROWS BETWEEN`, `COUNT() OVER` |
| 5 | `05_lag_wow_yoy.sql` | Week-over-week and year-over-year change; looking ahead with LEAD | `LAG`, `LEAD`, `NULLIF` |
| 6 | `06_audit_checks.sql` | Flag large weekly swings, classify them, analyse returns and run integrity checks | Anomaly flags, `ABS`, `DATEDIFF`, exception summary |

---

## Key findings

### 1. The import tool silently dropped data
SSMS's *Import Flat File* wizard **converted all 1,285 negative sales values (returns) to NULL** without failing. A post-load validation check caught it:

| Check | First import | After fix |
|---|---|---|
| Total rows | 421,570 | 421,570 |
| NULL sales values | **1,285** | **0** |
| Negative sales values | **0** | **1,285** |

**Fix:** The column was re-imported as text and converted with `CAST` in SQL. The raw table was kept unchanged as `walmart_sales_raw`, and the analysis runs on a clean copy.

### 2. Changing the grain without losing a cent
Aggregating departments into store-weeks produced **6,435 rows = 45 stores × 143 weeks**, so **no store has a missing week**. Total sales matched exactly before and after aggregation: **$6,737,218,987.11**.

### 3. Trend measures (Store 1 example)
- **All-time cumulative sales** reached about **$222.4 million** by 26 October 2012.
- **2012 year-to-date sales** were about **$68.2 million**, with the running total restarting each January.
- **4-week and 12-week moving averages** smooth the weekly series. A complete-window guard returns `NULL` for the first weeks, where fewer than four weeks of history exist.
- **Year-over-year growth** was positive in every week from September to late October 2012, ranging from **+0.2% to +9.1%**.

### 4. 222 unusual weeks reduced to 13
Across all stores, **222 store-weeks** moved by more than ±30% compared with the previous week. Classifying them:

| Assessment | Flagged weeks |
|---|---|
| Explained: holiday week (e.g. Thanksgiving, up to about +64%) | 148 |
| Explained: December season | 55 |
| Explained: post-holiday drop | 6 |
| **Unexplained: investigate** | **13** |

**94% of flags have a seasonal explanation**, so the review effort falls from 222 weeks to **13**.

### 5. Returns concentrated in one department
Negative sales total **−$88,161.56** across 1,285 rows. **Department 47 alone accounts for 254 negative weeks and −$53,188.06 (about 60% of all returns)**.

### 6. Data integrity: zero exceptions

| Check | Exceptions |
|---|---|
| Duplicate store-department-week rows | 0 |
| Missing weeks (gap not equal to 7 days) | 0 |
| NULL sales values | 0 |

---

## Concepts worth noting

- **ROWS vs RANGE:** `RANGE` treats rows with the same `ORDER BY` value as one peer group. On the raw table, where each date repeats once per department, `RANGE` gives every row of a date the same running total, while `ROWS` accumulates row by row. SQL Server's default frame (when `ORDER BY` is given without a frame) is `RANGE`, and `RANGE` does not support offsets such as `3 PRECEDING`, so all frames here are written explicitly with `ROWS`.
- **`LAG(x, 52)` is only safe on complete data:** It compares with the same week last year only if no weeks are missing. Step 2 and the gap check in Step 6 prove the series is complete.
- **`SUM(SUM()) OVER`:** The inner `SUM` aggregates stores into weekly company totals; the outer windowed `SUM` turns those totals into a running total.
- **Money as `DECIMAL(18,2)`**, not `FLOAT`, to avoid rounding errors accumulating in running totals.

---

## How to run

1. Download `train.csv` from the Kaggle link above.
2. In SSMS, create the database: `CREATE DATABASE WalmartDB;`
3. Right-click **WalmartDB → Tasks → Import Flat File**, select `train.csv`, name the table `walmart_sales`, and set **`Weekly_Sales` to `nvarchar(50)`** so that no values are dropped on import.
4. Run the scripts in this folder in numerical order, starting with `00_load_and_validate.sql`.

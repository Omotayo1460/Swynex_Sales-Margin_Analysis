# Task 02: Analyze Sales and Margins

## 1. Overview & Objective
Compute monthly `net_sales`, `gross_profit`, `margin_pct`, and `return_rate` from `retail_sales_clean` while preserving full auditability and reconciling every row before submission.

## 2. Tools & Environment
- **Database / Client:** PostgreSQL 18 via pgAdmin
- **Validation Workbook:** `validation-template (2)` (`T01`–`T03`)
- **Source Table:** `retail_sales_clean` (500 raw rows)

## 3. Repository Structure
- `README.md` — Project overview, methodology, assumptions, limitations, and validation summary
- `validation-template (2)` — Completed `T01`–`T03` validation checklist
- `evidence/t01_return_split.csv` — Raw pgAdmin export confirming `returned = 0` (`444`) and `returned = 1` (`39`)
- `evidence/t02_valid_rows.csv` — Raw pgAdmin export confirming `483` valid rows retained from `500` raw (`17` excluded)
- `evidence/validation_summary.csv` — Raw pgAdmin export confirming `79` summary buckets and `483` reconciled orders

## 4. Methodology (3-Block SQL Pipeline)
1. **Block 1 (`valid_rows`):** Applies read-time filters to retain only complete, valid transactions (`date`, `quantity`, `unit_price`, `unit_cost` are `NOT NULL`, and `returned IN (0, 1)`). No raw rows are deleted.
   - *Result:* `483` valid rows (`444` kept + `39` returned); `17` excluded.
2. **Block 2 (`aggregated`):** Groups the `483` valid rows by `(month, region, category)` into **79 unique summary buckets**. Computes:
   - `net_sales` (kept orders only, `returned = 0`)
   - `gross_profit` (kept orders only, `quantity * (unit_price - unit_cost)`)
   - `returned_orders` (`COUNT(*) FILTER (WHERE returned = 1)`)
   - `total_valid_orders` (`COUNT(*)`)
3. **Block 3 (Final `SELECT`):** Calculates formatted percentages using `NULLIF(net_sales, 0)` to guard against divide-by-zero in `margin_pct`, and `::numeric` casting with `ROUND(..., 2)` in `return_rate` to avoid integer truncation.

## 5. Assumptions
- **Returned Orders Excluded from Revenue/Profit:** Orders with `returned = 1` are counted in `total_valid_orders` and `returned_orders` for `return_rate`, but excluded from `net_sales` and `gross_profit`.
- **Reporting Grain:** Aggregation is performed at the `(month, region, category)` level so regional performance can be reviewed alongside monthly category totals.
- **Read-Time Filtering:** Invalid records (`17` rows) are excluded at query time rather than deleted from `retail_sales_clean` to preserve source lineage.

## 6. Limitations
- **Excluded Records:** The `17` rows with missing required fields or invalid `returned` flags are excluded from reported metrics; if they contain material revenue or returns, totals will slightly understate actuals.
- **Gross Profit Only:** `gross_profit` reflects product-level margin (`unit_price - unit_cost`) and does not account for operating expenses, marketing, shipping, or taxes.
- **Data Scope:** Metrics reflect the provided synthetic/sample dataset (`retail_sales_clean`).

## 7. Validation Summary
See `validation-template (2)` for full `T01`–`T03` test cases backed by exported CSV query results (`evidence/*.csv`) instead of screenshots:
- **T01 (Normal input):** `444` kept (`returned = 0`) + `39` returned (`returned = 1`) = `483` valid rows (`evidence/t01_return_split.csv`).
- **T02 (Missing/empty input):** Non-null filtering retains `483` of `500` raw rows (`17` excluded) (`evidence/t02_valid_rows.csv`).
- **T03 (Constraint violation):** `returned IN (0, 1)` enforced; `GROUP BY` collapses `483` valid rows into `79` buckets with zero row loss (`evidence/validation_summary.csv`).

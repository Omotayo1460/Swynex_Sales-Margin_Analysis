# Retail Sales & Margin Analysis (Synthetic Dataset)

## Overview
This submission package presents an audit-ready SQL cleaning, reconciliation, validation, and aggregation workflow for a **synthetic** retail sales dataset (500 raw records). It computes net sales, gross profit, gross margin percentage, and return rate across `month × region × category` buckets while documenting data quality exclusions and edge cases.

> **Data Notice:** All records in this project are **synthetic** and contain no passwords, API keys, real customer/student records, or confidential files.

## Deliverables
* `Analysis_output.xlsx` — Workbook containing the aggregated `Data` tab (79 `month × region × category` rows) and the two-column `Findings` summary tab.
* `Analysis_validation.xlsx` — Completed validation workbook (`validation-template`, test cases `T01`–`T03`) with expected results, observed results, `Pass` statuses, and evidence references.
* `RECONCILIATION.CSV` — Row-count and status reconciliation log tying raw input rows to valid, excluded, kept, and returned orders.
* Clean SQL script (`.sql`) — End-to-end PostgreSQL/pgAdmin transformation script (with scratch/ad-hoc queries removed) producing the validated and aggregated outputs.

## Reconciliation & Headline Metrics
* **Row Reconciliation:** 500 raw rows → 483 valid rows (17 excluded); 444 kept (`returned = 0`) + 39 returned (`returned = 1`).
* **Output Granularity:** 79 aggregated `month × region × category` rows.
* **Total Net Sales:** `716,540.00`
* **Total Gross Profit:** `251,428.17`
* **Overall Gross Margin (Weighted):** `~35.09%` (`251,428.17 / 716,540.00 × 100`)
* **Overall Return Rate (Weighted):** `~8.07%` (`39 / 483 × 100`)

## Methodology, Tools & Formatting
* **Tools:** PostgreSQL / pgAdmin for SQL filtering, `NULLIF` divide-by-zero protection, and aggregation; WPS Office / Excel for workbook formatting, `Findings`, and validation review.
* **Weighted Rates:** Overall margin and return rates are derived from total sums rather than simple averages of the 79 bucket rows.
* **Percentage Scale:** `margin_pct` and `return_rate` are stored on a `0–100` scale (e.g., `35.09` represents `35.09%`).
* **Validation Coverage:** `T01` (normal input / split counts), `T02` (missing/empty input exclusion), and `T03` (constraint/domain checks and zero-sales handling) all recorded `Pass` with query/log evidence.

## Key Anomaly & Limitations
* **2026-02 / East / Accessories:** Two isolated orders (`ORD-0029` and `ORD-0232`) both had `returned = 1`, resulting in `0.00` net sales, `0.00` gross profit, `NULL` margin (via `NULLIF`), and a `100%` return rate. Neither order has additional purchases elsewhere in the table.
* **Schema & Behavioral Limits:** No `customer_id`, tenure, or return-reason fields exist in the synthetic data, so `returned = 1` reflects order-level returns rather than confirmed repeat-customer or operational failure trends.
* **Reproducibility:** Run the cleaned SQL script against the synthetic source table in pgAdmin, export the 79-row summary and reconciliation counts, and confirm `Analysis_output.xlsx`, `Analysis_validation.xlsx`, and `RECONCILIATION.CSV` match before archival.

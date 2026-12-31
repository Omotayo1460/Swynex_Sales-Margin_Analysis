# Retail Sales & Margin Analysis (Synthetic Dataset)

## Overview

This submission package presents an audit-ready SQL cleaning, reconciliation, validation, and aggregation workflow for a synthetic retail sales dataset (500 raw records). It computes net sales, gross profit, gross margin percentage, and return rate across `month × region × category` buckets while documenting data quality exclusions, date-null scoping, and edge cases.

> **Data Notice:** All records in this project are synthetic and contain no passwords, API keys, real customer/student records, or confidential files.

## Deliverables

- **`Analysis_output.xlsx`** — Workbook containing the aggregated `Data` tab (79 `month × region × category` rows) and the two-column `Findings` summary tab.
- **`Analysis_validation.xlsx`** — Completed validation workbook (`validation-template`, test cases `T01–T03`) with expected results, observed results, `Pass` statuses, and evidence references.
- **`RECONCILIATION.CSV`** — Row-count and status reconciliation log tying raw input rows to valid, excluded, kept, and returned orders.
- **Clean SQL script (`.sql`)** — End-to-end PostgreSQL/pgAdmin transformation script (with scratch/ad-hoc queries removed) producing the validated and aggregated outputs.

## Reconciliation & Headline Metrics

- **Row Breakdown (500 total rows):**
  - **Dated non-returns (`returned = 0`, `DATE IS NOT NULL`):** 451 rows — `699,180.00` net sales (Power BI dashboard baseline)
  - **Undated non-returns (`returned = 0`, `DATE IS NULL`):** 9 rows — `17,360.00` net sales (included in `716,540.00` control total, excluded by `DATE` filtering in `Analysis_output`)
  - **Dated returns (`returned = 1`, `DATE IS NOT NULL`):** 39 rows — `55,790.00` returned value
  - **Undated returns (`returned = 1`, `DATE IS NULL`):** 1 row — `2,000.00` returned value (total returns across all dates: `57,790.00` across 40 rows)
- **Legacy Control Log Note (`RECONCILIATION.CSV`):** Previously recorded `483` valid rows (`17` excluded) and `444` kept + `39` returned, which does not match the `451 / 9 / 39 / 1` partition above and should be re-audited against the exact cleaning predicates.
- **Output Granularity:** 79 aggregated `month × region × category` rows.
- **Control Net Sales (`returned = 0`, all dates):** `716,540.00`
- **Dated Net Sales (`returned = 0 AND DATE IS NOT NULL`):** `699,180.00` (Power BI ~`699K`)
- **Control Gross Profit:** `251,428.17` (Power BI ~`244.66K` on dated slice; ~`34.99%` margin)
- **Overall Gross Margin (Weighted):** ~`35.09%` (`251,428.17 / 716,540.00 × 100`)
- **Overall Return Rate (Weighted):** ~`8.07%` on legacy `39 / 483 × 100` basis; Power BI displays `8.21%` as an unweighted average of pre-aggregated `0–100` rows.

## Methodology, Tools & Formatting

- **Tools:** PostgreSQL / pgAdmin for SQL filtering, `NULLIF` divide-by-zero protection, and aggregation; WPS Office / Excel for workbook formatting, `Findings`, and validation review.
- **Weighted Rates:** Overall margin and return rates are derived from total sums rather than simple averages of the 79 bucket rows.
- **Percentage Scale:** `margin_pct` and `return_rate` are stored on a `0–100` scale (e.g., `35.09` represents `35.09%`).
- **Validation Coverage:** `T01` (normal input / split counts), `T02` (missing/empty input exclusion), and `T03` (constraint/domain checks and zero-sales handling) all recorded `Pass` with query/log evidence.

## Key Anomaly & Limitations

- **Date-Null Scoping Variance (`17,360.00`):** Filtering `WHERE returned = 0` without `DATE IS NOT NULL` retains 9 undated rows totaling `17,360.00`, reconciling to `716,540.00` (`699,180.00 + 17,360.00`). Standardize whether `DATE IS NULL` rows are explicitly excluded from the control baseline or bucketed as `'Unknown'` in `Analysis_output`.
- **`2026-02 / East / Accessories`:** Two isolated orders (`ORD-0029` and `ORD-0232`) both had `returned = 1`, resulting in `0.00` net sales, `0.00` gross profit, `NULL` margin (via `NULLIF`), and a `100%` return rate. Neither order has additional purchases elsewhere in the table.
- **Schema & Behavioral Limits:** No `customer_id`, tenure, or return-reason fields exist in the synthetic data, so `returned = 1` reflects order-level returns rather than confirmed repeat-customer or operational failure trends.

## Reproducibility

Run the cleaned SQL script against the synthetic source table in pgAdmin, verify the 4-bucket row breakdown (`451 + 9 + 39 + 1 = 500`), export the 79-row summary and reconciliation counts, and confirm `Analysis_output.xlsx`, `Analysis_validation.xlsx`, and `RECONCILIATION.CSV` match before archival.

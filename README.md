# PhonePe UPI Payments Analysis (2018–2026)

End-to-end fintech data warehousing, exploratory analysis, and business intelligence dashboard built on **PhonePe Pulse UPI payment data (2018–2026)** across **36 states/UTs** and **783 districts** using **SQL Server**, **Python (Pandas, NumPy, Matplotlib)**, and **Power BI**.

## Project Overview

This project examines how digital UPI payments, transaction values, average ticket sizes, payment categories (`Retail`, `P2P`, `Utility`), and user/merchant adoption scaled from 2018 through Q2 2026. Rather than relying only on top-line averages, the analysis pairs aggregate growth metrics with district-level distribution checks (median, P90, skewness) and regional concentration metrics.

## Architecture & Data Model

- **SQL Server (`PhonePeUPIPaymentsAnalysis2026` on `LAPTOP-65JKV92E`):**
  - Staged and imported 9 source CSV files (`133,697` total records) and modeled a **Star Schema** with **4 dimension tables** and **6 fact tables**, verified 1-to-1 against source row counts:
    - **Dimensions:** `dim_state` (36), `dim_geography_district` (783), `dim_time_quarter` (34 quarters, `2018-Q1` to `2026-Q2`), `dim_transaction_type` (3)
    - **Facts:** `fact_map_transactions` (26,616), `fact_agg_transactions` (3,671), `fact_map_users` (26,622), `fact_map_merchants` (24,737), `fact_agg_users` (1,224), `fact_agg_merchants` (1,178)
- **Python Statistical & Trend Audit:**
  - Computed multi-year and quarterly transaction growth, average ticket size (`amount / count`), payment category shares, top state/district concentration, and district-quarter distribution metrics (mean, median, P90, skewness).
- **Power BI Report (`Import` mode, single-direction `1:*` relationships, explicit `_Measures` table):**
  - **Page 1 — Executive Overview:** Headline KPIs (`Total Transaction Value`, `Total Transactions`, `Avg Ticket Size`, `Median District-Quarter Value`, `Registered Users (Latest Qtr)`), annual value & ticket-size combo chart, payment category volume chart, quarterly transaction trend, top states bar chart, page navigation button, and creator credit.
  - **Page 2 — Regional & Adoption:** Top 10 districts by transaction volume, latest-quarter district user vs. merchant scatter plot, and a dual-axis quarterly line chart tracking registered users and registered merchants over time.

## Key Findings

- **Scale & Ticket Size Shift:** Across `26,616` district-quarter records in `map_transaction.csv`, total recorded volume reached **437.44B transactions** and **₹587.26T** in transaction value (`2026` reflects partial-year data through `2026-Q2`). Average ticket size peaked around `2020` (`₹1,826.60`) and eased to `₹1,187.23` in `2026` as frequent lower-value payments expanded.
- **Category Mix:** **Retail** accounts for **58.72%** of transaction volume (`256.88B`), followed by **P2P** at **34.05%** (`148.95B`) and **Utility** at **7.23%** (`31.61B`).
- **Heavy District Skewness & Regional Concentration:** District-quarter transaction value is strongly right-skewed (`mean = ₹22.06B` vs. `median = ₹4.82B`, `skew = +14.66`), driven by major urban/commercial hubs. The top 5 states (`Karnataka`, `Maharashtra`, `Telangana`, `Andhra Pradesh`, `Uttar Pradesh`) generate **53.46%** of total transaction value.
- **Latest-Quarter Footprint (`2026-Q2`):** District-level totals reach **711.65M** registered users and **50.71M** registered merchants.

## Dashboard Preview
![phonepe_analytics_2026](visuals/Final_Exec_Summary_View.png)
![phonepe_analytics_2026](visuals/Final_Regional_Deep_Dive_View.png)

## Repository Structure

```text
├── power_bi_report/    # Power BI (.pbix) interactive dashboard
├── python_script/      # Statistical & trend audit script
├── raw_data/           # Source PhonePe Pulse CSV datasets
├── sql_scripts/        # SQL Server schema, staging, and star-schema scripts
├── visuals/            # Exported dashboard screenshots and summary charts
└── README.md

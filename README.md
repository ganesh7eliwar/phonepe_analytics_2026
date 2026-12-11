# 📱 PhonePe UPI Payments Analytics (2018–2026)

An end-to-end **FinTech Data Analytics and Business Intelligence** project analyzing digital payment trends, transaction growth, payment categories, regional performance, and user and merchant adoption using **Microsoft SQL Server, Python, and Power BI**.

The analysis uses PhonePe Pulse UPI data spanning **2018 to Q2 2026**, covering **36 states/UTs and 783 districts**.

The project combines SQL-based data warehousing, dimensional modeling, Python statistical analysis, and interactive Power BI reporting to understand the growth and geographical distribution of digital payments in India.

## 🎯 Business Problem

The expansion of UPI has transformed India's digital payment ecosystem. Understanding this growth requires more than looking at overall transaction totals.

This project investigates the following business questions:

- How have UPI transaction volumes and transaction values evolved over time?
- How has the average transaction value changed across years?
- Which transaction categories contribute the largest share of transaction volume?
- Which states and districts account for the largest transaction values?
- How unevenly are transactions distributed across districts?
- How have registered users and merchants grown across regions?
- What does the latest available quarter reveal about the adoption footprint?

The objective is to translate large-scale payment data into meaningful business and regional insights.

## 🧰 Tools & Technologies

| Category | Tools / Technologies |
|---|---|
| 🗄️ Database | Microsoft SQL Server |
| 💻 SQL Environment | SQL Server Management Studio (SSMS) |
| 🐍 Programming | Python |
| 🧮 Data Analysis | Pandas, NumPy |
| 📈 Data Visualization | Matplotlib |
| 📊 Business Intelligence | Power BI Desktop |
| 🌿 Version Control | Git, GitHub |

## 📂 Dataset Overview

The repository contains nine PhonePe Pulse CSV datasets organized into three analytical groups.

### Aggregated Data

| Dataset | Description |
|---|---|
| `aggregated_transaction.csv` | State-level quarterly transaction counts by transaction type |
| `aggregated_user.csv` | State-level quarterly registered user information |
| `aggregated_merchant.csv` | State-level quarterly registered merchant information |

### Map Data

| Dataset | Description |
|---|---|
| `map_transaction.csv` | District-level quarterly transaction counts and values |
| `map_user.csv` | District-level quarterly registered user information |
| `map_merchant.csv` | District-level quarterly registered merchant information |

### Top Data

| Dataset | Description |
|---|---|
| `top_transaction.csv` | Top transaction entities by geographical level |
| `top_user.csv` | Top user entities by geographical level |
| `top_merchant.csv` | Top merchant entities by geographical level |

**Geographical coverage:** 36 states/UTs and 783 districts.

**Observation period:** 2018 Q1 to 2026 Q2.

## 🏗️ Data Architecture & SQL Server Modeling

The project uses Microsoft SQL Server to stage the source CSV files and build a dimensional data model.

**Database:** `PhonePeUPIPaymentsAnalysis2026`

### 1. Staging Layer

Nine staging tables are created to accommodate the source datasets:

- `stg_aggregated_merchant`
- `stg_aggregated_transaction`
- `stg_aggregated_user`
- `stg_map_merchant`
- `stg_map_transaction`
- `stg_map_user`
- `stg_top_merchant`
- `stg_top_transaction`
- `stg_top_user`

The corresponding raw tables are used by the dimensional modeling script.

### 2. Star Schema Design

The dimensional model contains **4 dimension tables and 6 fact tables**.

#### Dimension Tables

| Table | Rows | Description |
|---|---:|---|
| `dim_state` | 36 | State-level geographical attributes |
| `dim_geography_district` | 783 | District and state relationships |
| `dim_time_quarter` | 34 | Quarterly time attributes from 2018 Q1 to 2026 Q2 |
| `dim_transaction_type` | 3 | Transaction categories |

#### Fact Tables

| Table | Rows | Description |
|---|---:|---|
| `fact_map_transactions` | 26,616 | District-level transaction counts and values |
| `fact_agg_transactions` | 3,671 | State-level transaction counts by transaction type |
| `fact_map_users` | 26,622 | District-level registered users |
| `fact_map_merchants` | 24,737 | District-level registered merchants |
| `fact_agg_users` | 1,224 | State-level registered users |
| `fact_agg_merchants` | 1,178 | State-level registered merchants |

The model uses relational keys to connect the fact tables to the relevant geographical, time, and transaction-type dimensions.

### 3. SQL Development Activities

- Creating the database and staging tables.
- Importing source datasets into SQL Server.
- Standardizing state and district identifiers.
- Building dimension tables.
- Creating fact tables using aggregations.
- Defining primary keys and foreign key relationships.
- Verifying row counts across source and modeled data.

## 🔍 Python Statistical & Trend Analysis

The notebook `python_script/trend_audit_script.ipynb` uses Pandas, NumPy, and Matplotlib to investigate transaction growth, regional concentration, and adoption trends.

### 1. 📈 Yearly Transaction Trends

- Aggregating transaction counts and transaction values by year.
- Calculating average ticket size.
- Measuring year-over-year changes in transaction counts and values.
- Comparing transaction growth with average transaction value trends.

### 2. 📊 Distribution & Skewness Analysis

District-quarter transaction records are analyzed using:

- Mean
- Median
- Standard deviation
- P90
- Skewness

This helps reveal how transaction activity is distributed across geographical regions.

### 3. 💳 Transaction Category Analysis

The notebook evaluates the contribution of Retail, P2P, and Utility payments to overall transaction volume.

### 4. 🌍 Regional Concentration Analysis

- Ranking states by transaction value.
- Calculating transaction-value contribution percentages.
- Identifying the leading districts by transaction value.
- Measuring the concentration of transaction value across leading states.

### 5. 👥 User & Merchant Adoption

The notebook examines registered users and registered merchants in the latest available quarter, using district-level quarterly records.

## 📊 Key Business Metrics

### Transaction Scale

| Metric | Result |
|---|---:|
| District-quarter transaction records | 26,616 |
| Transaction count (2018–2026 Q2) | 437.44 billion |
| Transaction value (2018–2026 Q2) | ₹587.26 trillion |
| Highest annual transaction value | ₹155.38 trillion (2025) |
| Highest annual transaction count | 128.54 billion (2025) |

*The 2026 figures represent a partial year through Q2.*

### Transaction Category Mix

| Transaction Category | Transaction Count | Share |
|---|---:|---:|
| Retail | 256.88 billion | 58.72% |
| P2P | 148.95 billion | 34.05% |
| Utility | 31.61 billion | 7.23% |

### Latest-Quarter Adoption — 2026 Q2

| Metric | Result |
|---|---:|
| Registered Users | 711.65 million |
| Registered Merchants | 50.71 million |

## 💡 Key Findings & Insights

### 1. 🚀 Growth in Digital Transactions

- Transaction counts and transaction values increased substantially between 2018 and 2025.
- Annual transaction value reached approximately **₹155.38 trillion in 2025**.
- Annual transaction volume reached approximately **128.54 billion in 2025**.

### 2. 💰 Average Ticket Size Trend

Average ticket size is calculated as:

`Average Ticket Size = Total Transaction Value / Total Transaction Count`

| Year | Average Ticket Size |
|---|---:|
| 2018 | ₹1,467.14 |
| 2019 | ₹1,524.59 |
| 2020 | ₹1,826.60 |
| 2021 | ₹1,793.10 |
| 2022 | ₹1,629.53 |
| 2023 | ₹1,471.36 |
| 2024 | ₹1,305.83 |
| 2025 | ₹1,208.74 |
| 2026 Q1–Q2 | ₹1,187.23 |

The average ticket size peaked in 2020 and subsequently declined. This indicates that transaction volume expanded faster than transaction value over the later years of the observed period.

### 3. 💳 Retail Payments Dominate Transaction Volume

Retail payments contribute **58.72%** of the transaction count, followed by P2P at **34.05%** and Utility payments at **7.23%**.

This highlights the substantial contribution of retail transactions to the overall UPI payment mix.

### 4. 🌍 Regional Concentration of Transaction Value

The five leading states by transaction value are:

| State | Share of Total Transaction Value |
|---|---:|
| Karnataka | 11.80% |
| Maharashtra | 11.59% |
| Telangana | 11.21% |
| Andhra Pradesh | 10.55% |
| Uttar Pradesh | 8.31% |

Together, these five states contribute **53.46%** of the total transaction value represented in the analysis.

### 5. 📍 Uneven District-Level Distribution

The district-quarter transaction-value distribution is strongly right-skewed:

| Statistical Measure | Transaction Value |
|---|---:|
| Mean | ₹22.06 billion |
| Median | ₹4.82 billion |
| P90 | ₹56.13 billion |
| Skewness | +14.66 |

The large gap between mean and median indicates that transaction value is concentrated in a relatively small number of high-activity district-quarter observations.

### 6. 👥 User & Merchant Adoption

In the latest available quarter, **2026 Q2**, district-level totals reach:

- **711.65 million registered users**
- **50.71 million registered merchants**

These metrics provide a view of the scale of user and merchant adoption represented in the source data.

## 📊 Power BI Dashboard

The Power BI report presents the analysis across two pages.

### Page 1 — Executive Overview

The executive overview includes:

- Total Transaction Value
- Total Transactions
- Average Ticket Size
- Median District-Quarter Value
- Registered Users (Latest Quarter)
- Annual transaction value and average ticket-size trends
- Transaction category mix
- Quarterly transaction trends
- Top states by transaction value

### Page 2 — Regional & Adoption Analysis

The regional analysis includes:

- Top 10 districts by transaction volume
- Latest-quarter district-level user and merchant comparison
- Quarterly registered user trends
- Quarterly registered merchant trends

**Power BI report file:**

`power_bi_report/PhonePe_Analytics_2026.pbix`

### Dashboard Previews

**Executive Overview**

![PhonePe Executive Summary](visuals/Final_Exec_Summary_View.png)

**Regional & Adoption Analysis**

![PhonePe Regional Deep Dive](visuals/Final_Regional_Deep_Dive_View.png)

## 🗂️ Repository Structure

```text
phonepe_analytics_2026/
│
├── README.md
├── .gitignore
│
├── raw_data/
│   ├── aggregated_merchant.csv
│   ├── aggregated_transaction.csv
│   ├── aggregated_user.csv
│   ├── map_merchant.csv
│   ├── map_transaction.csv
│   ├── map_user.csv
│   ├── top_merchant.csv
│   ├── top_transaction.csv
│   └── top_user.csv
│
├── sql_scripts/
│   ├── script_to_create_database_and_tables.sql
│   ├── script_to_create_fact_and_dimension_tables.sql
│   └── script_to_verify_tables.sql
│
├── python_script/
│   ├── trend_audit_script.ipynb
│   └── phonepe_audit_summary.png
│
├── power_bi_report/
│   └── PhonePe_Analytics_2026.pbix
│
└── visuals/
    ├── Final_Exec_Summary_View.png
    ├── Final_Regional_Deep_Dive_View.png
    └── phonepe_logo.png
```

## ▶️ How to Explore This Repository

### Step 1 — Clone the Repository

```bash
git clone https://github.com/ganesh7eliwar/phonepe_analytics_2026.git
```

### Step 2 — Set Up SQL Server

1. Open SQL Server Management Studio.
2. Execute `sql_scripts/script_to_create_database_and_tables.sql`.
3. Import the nine CSV files into the corresponding staging tables.
4. Execute `sql_scripts/script_to_create_fact_and_dimension_tables.sql`.
5. Execute `sql_scripts/script_to_verify_tables.sql` to inspect the source table row counts.

### Step 3 — Run Python Analysis

Open `python_script/trend_audit_script.ipynb` in Jupyter Notebook or VS Code.

Install the required libraries:

```bash
pip install pandas numpy matplotlib
```

The notebook reads the source CSV files from the `raw_data/` directory using relative paths.

### Step 4 — Explore the Power BI Dashboard

Open `power_bi_report/PhonePe_Analytics_2026.pbix` using Power BI Desktop.

## 👤 Author

**Ganesh Sateliwar**

- GitHub: [@ganesh7eliwar](https://github.com/ganesh7eliwar)
- Repository: [phonepe_analytics_2026](https://github.com/ganesh7eliwar/phonepe_analytics_2026)

---

📌 **Project Focus:** FinTech analytics, SQL data warehousing, dimensional modeling, transaction trend analysis, statistical analysis, regional concentration, user and merchant adoption, and Power BI reporting.

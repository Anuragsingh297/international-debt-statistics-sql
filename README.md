# Analysis of International Debt Statistics — SQL Data Analysis

An end-to-end **SQL exploratory data analysis and economic trend study** of international external debt across **124 countries** and **25 distinct World Bank debt indicators**, identifying sovereign borrowing concentration, debt service burdens, and key long-term financial indicators.

## Executive Summary & Key Findings
- **Global Coverage & Integrity:** Cleaned and audited external debt records spanning **124 distinct economies** and **25 standardized World Bank IDS indicators** (`DT.AMT.*`, `DT.DIS.*`, `DT.INT.*`), ensuring zero duplicate country-indicator records and valid positive cash-flow metrics.
- **Leading Debtor:** Identified **China** as the largest single debtor economy at **$285.8B**, followed by Brazil ($280.6B), South Asia ($247.6B), and the Russian Federation ($191.3B).
- **Debt Concentration (Pareto Trend):** Window-function cumulative share analysis shows that the **top 10 reporting economies account for over 60% of aggregate external debt flows**, highlighting high concentration risk in emerging markets.
- **Dominance of Long-Term Principal Repayments:** `DT.AMT.DLXF.CD` (*Principal repayments on external debt, long-term*) drives the highest average debt per country, making **long-term debt amortization and disbursement indicators** the most critical metrics for tracking global macroeconomic stability.

## Strategic Recommendations
1. **Prioritize Long-Term Debt Service Tracking (`DT.AMT.DLXF.CD`, `DT.INT.DLXF.CD`):** Long-term principal repayments and interest flows represent the primary liquidity pressure on developing nations and should anchor sovereign risk dashboards.
2. **Monitor Private Nonguaranteed Exposure (`DT.AMT.DPNG.CD`):** In major emerging markets like China and Brazil, private nonguaranteed corporate borrowing accounts for a substantial share of refinancing risk outside official government balance sheets.
3. **Compare Disbursements vs. Repayments (`DT.DIS.DLXF.CD` vs. `DT.AMT.DLXF.CD`):** Tracking net resource transfers helps identify countries experiencing capital outflows rather than growth-financing inflows.

## Tech Stack
- **SQL (MySQL / PostgreSQL / SQLite compatible):** DDL, Data Quality Audits, Views, Aggregations, Subqueries, CTEs (`WITH`), and Window Functions (`RANK()`, `ROW_NUMBER()`, cumulative `SUM() OVER`)
- **Python:** `sqlite3`, `pandas`, `matplotlib`, `seaborn` (for automated validation, CSV exports, and chart generation)

## Project Structure
~~~text
international-debt-statistics-sql/
├── data/
│   ├── README.md                          # World Bank IDS schema & indicator overview
│   └── international_debt.csv             # 124 countries × 25 debt indicators dataset
├── sql/
│   ├── 01_schema_and_cleaning.sql         # Schema DDL, NULL/duplicate audits & cleaned view
│   ├── 02_exploratory_analysis.sql        # Country counts, top debtors & indicator averages
│   └── 03_economic_trends.sql             # CTEs, Pareto window functions & flow breakdowns
├── scripts/
│   └── build_and_run.py                   # Executes SQL queries & generates tables/charts
├── reports/
│   ├── tables/                            # Exported SQL query result CSVs
│   └── figures/                           # Top debtors, indicator averages & flow mix charts
└── requirements.txt
~~~

## How to Run Locally
~~~bash
# 1. Install dependencies
pip install -r requirements.txt

# 2. Build database, execute SQL queries, and export tables & charts
python3 scripts/build_and_run.py
~~~

## Author
**Anurag Singh** — B.Tech, IIT (BHU) Varanasi

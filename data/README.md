# Dataset Overview

This repository analyzes the **World Bank International Debt Statistics (IDS)** schema covering **124 developing economies** across **25 distinct external debt indicators** (`DT.AMT.*`, `DT.DIS.*`, and `DT.INT.*`), measured in current US dollars.

## Columns
- `country_name` — Reporting country or economic group (124 distinct entities)
- `country_code` — ISO-3 country code
- `indicator_name` — Full World Bank debt indicator description
- `indicator_code` — Standardized World Bank IDS series code (25 distinct indicators)
- `debt` — External debt flow amount in current US$

## Reproducibility
`scripts/build_and_run.py` automatically creates `data/international_debt.csv`, loads it into a local SQLite database, validates data quality (NULLs, duplicates, non-positive values), executes all scripts in `sql/`, and exports query tables and charts to `reports/`.

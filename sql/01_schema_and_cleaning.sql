-- ============================================================================
-- 01_schema_and_cleaning.sql
-- Schema Definition, Data Integrity Audits, and Cleaned Analytical View
-- Compatible with MySQL 8+, PostgreSQL, and SQLite 3
-- ============================================================================

DROP VIEW IF EXISTS v_clean_international_debt;
DROP TABLE IF EXISTS international_debt;

CREATE TABLE international_debt (
    country_name    VARCHAR(100) NOT NULL,
    country_code    VARCHAR(10)  NOT NULL,
    indicator_name  VARCHAR(255) NOT NULL,
    indicator_code  VARCHAR(50)  NOT NULL,
    debt            NUMERIC(18, 2)
);

-- Data Integrity Audit Queries (run after loading data):
-- 1. Check total rows and missing values
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN country_name IS NULL OR TRIM(country_name) = '' THEN 1 ELSE 0 END) AS null_country,
    SUM(CASE WHEN indicator_code IS NULL OR TRIM(indicator_code) = '' THEN 1 ELSE 0 END) AS null_indicator,
    SUM(CASE WHEN debt IS NULL THEN 1 ELSE 0 END) AS null_debt,
    SUM(CASE WHEN debt <= 0 THEN 1 ELSE 0 END) AS non_positive_debt
FROM international_debt;

-- 2. Check duplicate (country_code, indicator_code) grain
SELECT
    country_code,
    indicator_code,
    COUNT(*) AS duplicate_count
FROM international_debt
GROUP BY country_code, indicator_code
HAVING COUNT(*) > 1;

-- 3. Create cleaned analytical view excluding NULL or non-positive records
CREATE VIEW v_clean_international_debt AS
SELECT
    TRIM(country_name)   AS country_name,
    UPPER(TRIM(country_code)) AS country_code,
    TRIM(indicator_name) AS indicator_name,
    UPPER(TRIM(indicator_code)) AS indicator_code,
    CASE
        WHEN indicator_code LIKE 'DT.AMT.%' THEN 'Principal Repayments (AMT)'
        WHEN indicator_code LIKE 'DT.DIS.%' THEN 'Disbursements (DIS)'
        WHEN indicator_code LIKE 'DT.INT.%' THEN 'Interest Payments (INT)'
        ELSE 'Other'
    END AS debt_flow_category,
    CASE
        WHEN indicator_code LIKE '%DLXF%' THEN 'Long-Term Total'
        WHEN indicator_code LIKE '%DPNG%' THEN 'Private Nonguaranteed'
        WHEN indicator_code LIKE '%OFFT%' OR indicator_code LIKE '%BLAT%' OR indicator_code LIKE '%MLAT%' THEN 'Official Creditors'
        ELSE 'Private Creditors'
    END AS creditor_segment,
    CAST(debt AS REAL) AS debt
FROM international_debt
WHERE debt IS NOT NULL
  AND debt > 0;

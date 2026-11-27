-- ============================================================================
-- 02_exploratory_analysis.sql
-- Core Exploratory SQL Analysis across 124 Countries & 25 Debt Indicators
-- ============================================================================

-- Q1: Dataset Coverage — Distinct Countries, Indicators, and Total Global Debt
SELECT
    COUNT(DISTINCT country_name)   AS total_distinct_countries,
    COUNT(DISTINCT indicator_code) AS total_distinct_indicators,
    COUNT(*)                       AS total_valid_records,
    ROUND(SUM(debt) / 1e9, 2)      AS total_global_debt_usd_billions
FROM v_clean_international_debt;

-- Q2: Top 10 Debtor Countries by Total External Debt (Identifies China at ~$285.8B)
SELECT
    country_name,
    country_code,
    COUNT(DISTINCT indicator_code) AS reported_indicators,
    ROUND(SUM(debt) / 1e9, 2)      AS total_debt_usd_billions
FROM v_clean_international_debt
GROUP BY country_name, country_code
ORDER BY total_debt_usd_billions DESC
LIMIT 10;

-- Q3: Country with the Lowest Reported Total Debt
SELECT
    country_name,
    country_code,
    ROUND(SUM(debt) / 1e6, 2) AS total_debt_usd_millions
FROM v_clean_international_debt
GROUP BY country_name, country_code
ORDER BY total_debt_usd_millions ASC
LIMIT 5;

-- Q4: Average Debt Across All 25 Distinct Debt Indicators
SELECT
    indicator_code,
    indicator_name,
    COUNT(DISTINCT country_name) AS country_count,
    ROUND(AVG(debt) / 1e6, 2)    AS avg_debt_usd_millions,
    ROUND(SUM(debt) / 1e9, 2)    AS total_debt_usd_billions
FROM v_clean_international_debt
GROUP BY indicator_code, indicator_name
ORDER BY avg_debt_usd_millions DESC;

-- Q5: Highest Single Principal Repayment on Long-Term External Debt (DT.AMT.DLXF.CD)
SELECT
    country_name,
    indicator_code,
    indicator_name,
    ROUND(debt / 1e9, 2) AS principal_repayment_usd_billions
FROM v_clean_international_debt
WHERE indicator_code = 'DT.AMT.DLXF.CD'
ORDER BY debt DESC
LIMIT 10;

-- Q6: Most Frequently Reported Debt Indicators Across Countries
SELECT
    indicator_code,
    indicator_name,
    COUNT(*) AS reporting_countries
FROM v_clean_international_debt
GROUP BY indicator_code, indicator_name
ORDER BY reporting_countries DESC, indicator_code ASC
LIMIT 10;

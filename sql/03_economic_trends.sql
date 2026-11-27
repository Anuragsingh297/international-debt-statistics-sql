-- ============================================================================
-- 03_economic_trends.sql
-- Advanced CTEs & Window Functions: Concentration, Flow Mix & Long-Term Debt
-- ============================================================================

-- Q7: Global Debt Concentration — Pareto / Cumulative Share of Top 15 Debtors
WITH country_totals AS (
    SELECT
        country_name,
        SUM(debt) AS total_debt
    FROM v_clean_international_debt
    GROUP BY country_name
),
ranked_debtors AS (
    SELECT
        country_name,
        total_debt,
        RANK() OVER (ORDER BY total_debt DESC) AS debt_rank,
        ROUND(100.0 * total_debt / SUM(total_debt) OVER (), 2) AS pct_of_global_debt,
        ROUND(
            100.0 * SUM(total_debt) OVER (ORDER BY total_debt DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
            / SUM(total_debt) OVER (),
            2
        ) AS cumulative_pct_global_debt
    FROM country_totals
)
SELECT
    debt_rank,
    country_name,
    ROUND(total_debt / 1e9, 2) AS total_debt_usd_billions,
    pct_of_global_debt,
    cumulative_pct_global_debt
FROM ranked_debtors
WHERE debt_rank <= 15;

-- Q8: Debt Composition by Flow Category (Principal Repayments vs Disbursements vs Interest)
SELECT
    debt_flow_category,
    COUNT(DISTINCT indicator_code) AS indicator_count,
    ROUND(SUM(debt) / 1e9, 2)      AS total_usd_billions,
    ROUND(100.0 * SUM(debt) / (SELECT SUM(debt) FROM v_clean_international_debt), 2) AS pct_share
FROM v_clean_international_debt
GROUP BY debt_flow_category
ORDER BY total_usd_billions DESC;

-- Q9: Long-Term Debt Indicator Dominance (Supporting Long-Term Monitoring Recommendations)
WITH indicator_totals AS (
    SELECT
        indicator_code,
        indicator_name,
        debt_flow_category,
        SUM(debt) AS total_debt,
        COUNT(DISTINCT country_name) AS reporting_countries
    FROM v_clean_international_debt
    GROUP BY indicator_code, indicator_name, debt_flow_category
)
SELECT
    indicator_code,
    indicator_name,
    debt_flow_category,
    reporting_countries,
    ROUND(total_debt / 1e9, 2) AS total_usd_billions,
    ROUND(100.0 * total_debt / SUM(total_debt) OVER (), 2) AS share_of_global_debt_pct
FROM indicator_totals
ORDER BY total_debt DESC
LIMIT 10;

-- Q10: Top Indicator per Major Debtor Economy (Window Function)
WITH top_10_countries AS (
    SELECT country_name
    FROM v_clean_international_debt
    GROUP BY country_name
    ORDER BY SUM(debt) DESC
    LIMIT 10
),
ranked_indicators AS (
    SELECT
        d.country_name,
        d.indicator_code,
        d.indicator_name,
        d.debt,
        ROW_NUMBER() OVER (PARTITION BY d.country_name ORDER BY d.debt DESC) AS rn
    FROM v_clean_international_debt d
    INNER JOIN top_10_countries t ON d.country_name = t.country_name
)
SELECT
    country_name,
    indicator_code AS dominant_indicator_code,
    indicator_name AS dominant_indicator_name,
    ROUND(debt / 1e9, 2) AS indicator_debt_usd_billions
FROM ranked_indicators
WHERE rn = 1
ORDER BY indicator_debt_usd_billions DESC;

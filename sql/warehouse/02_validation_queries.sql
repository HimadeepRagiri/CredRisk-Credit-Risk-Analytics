-- Applicant grain and uniqueness
SELECT
    COUNT_BIG(*) AS row_count,
    COUNT_BIG(DISTINCT SK_ID_CURR) AS distinct_applicants,
    COUNT_BIG(*) - COUNT_BIG(DISTINCT SK_ID_CURR) AS duplicate_key_count
FROM dbo.gold_credit_risk_mart;

-- Target outcome distribution
SELECT
    TARGET,
    COUNT_BIG(*) AS applicant_count,
    CAST(1.0 * COUNT_BIG(*) / SUM(COUNT_BIG(*)) OVER () AS DECIMAL(12, 6)) AS applicant_share
FROM dbo.gold_credit_risk_mart
GROUP BY TARGET
ORDER BY TARGET;

-- Observed outcomes by credit-burden tier
SELECT *
FROM dbo.vw_credit_burden_performance
ORDER BY CASE CREDIT_BURDEN_TIER
    WHEN 'Low' THEN 1
    WHEN 'Moderate' THEN 2
    WHEN 'High' THEN 3
    ELSE 4
END;

-- External bureau overdue exposure
SELECT TOP 25
    SK_ID_CURR,
    BUREAU_ACCOUNT_COUNT,
    BUREAU_ACTIVE_COUNT,
    BUREAU_OVERDUE_AMOUNT,
    BUREAU_TOTAL_DEBT,
    TARGET
FROM dbo.gold_credit_risk_mart
WHERE BUREAU_OVERDUE_AMOUNT > 0
ORDER BY BUREAU_OVERDUE_AMOUNT DESC;

-- Missing-value analysis
SELECT
    SUM(CASE WHEN AMT_INCOME_TOTAL IS NULL THEN 1 ELSE 0 END) AS null_income,
    SUM(CASE WHEN AMT_CREDIT IS NULL THEN 1 ELSE 0 END) AS null_credit,
    SUM(CASE WHEN AMT_ANNUITY IS NULL THEN 1 ELSE 0 END) AS null_annuity,
    SUM(CASE WHEN CREDIT_BURDEN_TIER IS NULL THEN 1 ELSE 0 END) AS null_burden_tier
FROM dbo.gold_credit_risk_mart;

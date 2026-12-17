-- Credit-burden analysis
SELECT
    CREDIT_BURDEN_TIER,
    COUNT_BIG(*) AS applicant_count,
    SUM(CASE WHEN TARGET = 1 THEN 1 ELSE 0 END) AS payment_difficulty_count_2y,
    CAST(1.0 * SUM(CASE WHEN TARGET = 1 THEN 1 ELSE 0 END)
         / NULLIF(COUNT_BIG(*), 0) AS DECIMAL(12, 6)) AS observed_default_rate_2y,
    AVG(CAST(CREDIT_TO_INCOME_RATIO AS DECIMAL(12, 4))) AS avg_credit_to_income
FROM dbo.gold_credit_risk_mart
GROUP BY CREDIT_BURDEN_TIER
ORDER BY applicant_count DESC;

-- Education-level outcomes
WITH education_summary AS (
    SELECT
        NAME_EDUCATION_TYPE,
        COUNT_BIG(*) AS applicant_count,
        SUM(CASE WHEN TARGET = 1 THEN 1 ELSE 0 END) AS payment_difficulty_count_2y
    FROM dbo.gold_credit_risk_mart
    GROUP BY NAME_EDUCATION_TYPE
)
SELECT
    NAME_EDUCATION_TYPE,
    applicant_count,
    payment_difficulty_count_2y,
    CAST(1.0 * payment_difficulty_count_2y / NULLIF(applicant_count, 0) AS DECIMAL(12, 6)) AS observed_default_rate_2y
FROM education_summary
ORDER BY observed_default_rate_2y DESC;

-- Credit-to-income quartiles
WITH ratio_quartiles AS (
    SELECT
        SK_ID_CURR,
        TARGET,
        CREDIT_TO_INCOME_RATIO,
        NTILE(4) OVER (ORDER BY CREDIT_TO_INCOME_RATIO) AS credit_to_income_quartile
    FROM dbo.gold_credit_risk_mart
    WHERE CREDIT_TO_INCOME_RATIO IS NOT NULL
)
SELECT
    credit_to_income_quartile,
    COUNT_BIG(*) AS applicant_count,
    AVG(CAST(CREDIT_TO_INCOME_RATIO AS DECIMAL(12, 4))) AS average_credit_to_income_ratio,
    AVG(CAST(TARGET AS DECIMAL(12, 6))) AS observed_default_rate_2y
FROM ratio_quartiles
GROUP BY credit_to_income_quartile
ORDER BY credit_to_income_quartile;

-- Highest bureau overdue balances
WITH ranked_overdue AS (
    SELECT
        SK_ID_CURR,
        BUREAU_OVERDUE_AMOUNT,
        BUREAU_ACCOUNT_COUNT,
        TARGET,
        ROW_NUMBER() OVER (ORDER BY BUREAU_OVERDUE_AMOUNT DESC, SK_ID_CURR) AS overdue_rank
    FROM dbo.gold_credit_risk_mart
)
SELECT TOP 50
    overdue_rank,
    SK_ID_CURR,
    BUREAU_OVERDUE_AMOUNT,
    BUREAU_ACCOUNT_COUNT,
    TARGET
FROM ranked_overdue
WHERE BUREAU_OVERDUE_AMOUNT > 0
ORDER BY overdue_rank;

-- Previous application outcomes by income type
SELECT
    NAME_INCOME_TYPE,
    COUNT_BIG(*) AS applicant_count,
    SUM(PREVIOUS_APPLICATION_COUNT) AS previous_application_count,
    SUM(PREVIOUS_APPROVED_COUNT) AS previous_approved_count,
    SUM(PREVIOUS_REFUSED_COUNT) AS previous_refused_count,
    CAST(1.0 * SUM(PREVIOUS_APPROVED_COUNT)
         / NULLIF(SUM(PREVIOUS_APPLICATION_COUNT), 0) AS DECIMAL(12, 6)) AS previous_approval_rate
FROM dbo.gold_credit_risk_mart
GROUP BY NAME_INCOME_TYPE
ORDER BY previous_application_count DESC;

-- Fact and mart reconciliation.
SELECT 'gold_credit_risk_mart' AS table_name, COUNT_BIG(*) AS row_count,
       COUNT_BIG(DISTINCT SK_ID_CURR) AS distinct_applicants
FROM dbo.gold_credit_risk_mart
UNION ALL
SELECT 'gold_dim_applicant', COUNT_BIG(*), COUNT_BIG(DISTINCT SK_ID_CURR)
FROM dbo.gold_dim_applicant
UNION ALL
SELECT 'gold_fact_application', COUNT_BIG(*), COUNT_BIG(DISTINCT SK_ID_CURR)
FROM dbo.gold_fact_application;

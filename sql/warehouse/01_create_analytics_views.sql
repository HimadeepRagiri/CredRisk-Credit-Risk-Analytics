CREATE OR ALTER VIEW dbo.vw_portfolio_overview AS
SELECT
    COUNT_BIG(*) AS total_applicants,
    SUM(CASE WHEN TARGET = 1 THEN CAST(1 AS BIGINT) ELSE CAST(0 AS BIGINT) END) AS payment_difficulty_applicants_2y,
    CAST(1.0 * SUM(CASE WHEN TARGET = 1 THEN 1 ELSE 0 END) / NULLIF(COUNT_BIG(*), 0) AS DECIMAL(12, 6)) AS observed_default_rate_2y,
    AVG(CAST(AMT_INCOME_TOTAL AS DECIMAL(18, 2))) AS average_annual_income,
    AVG(CAST(AMT_CREDIT AS DECIMAL(18, 2))) AS average_requested_credit,
    AVG(CAST(AMT_ANNUITY AS DECIMAL(18, 2))) AS average_annuity,
    SUM(CAST(AMT_CREDIT AS DECIMAL(20, 2))) AS total_requested_credit,
    SUM(CAST(BUREAU_OVERDUE_AMOUNT AS DECIMAL(20, 2))) AS total_bureau_overdue_amount
FROM dbo.gold_credit_risk_mart;


CREATE OR ALTER VIEW dbo.vw_credit_burden_performance AS
SELECT
    CREDIT_BURDEN_TIER,
    COUNT_BIG(*) AS applicant_count,
    SUM(CASE WHEN TARGET = 1 THEN 1 ELSE 0 END) AS payment_difficulty_count_2y,
    CAST(1.0 * SUM(CASE WHEN TARGET = 1 THEN 1 ELSE 0 END) / NULLIF(COUNT_BIG(*), 0) AS DECIMAL(12, 6)) AS observed_default_rate_2y,
    AVG(CAST(AMT_INCOME_TOTAL AS DECIMAL(18, 2))) AS average_annual_income,
    AVG(CAST(AMT_CREDIT AS DECIMAL(18, 2))) AS average_requested_credit,
    AVG(CAST(CREDIT_TO_INCOME_RATIO AS DECIMAL(12, 4))) AS average_credit_to_income_ratio,
    SUM(CAST(BUREAU_OVERDUE_AMOUNT AS DECIMAL(20, 2))) AS total_bureau_overdue_amount
FROM dbo.gold_credit_risk_mart
GROUP BY CREDIT_BURDEN_TIER;


CREATE OR ALTER VIEW dbo.vw_bureau_risk_indicators AS
SELECT
    SK_ID_CURR,
    BUREAU_ACCOUNT_COUNT,
    BUREAU_ACTIVE_COUNT,
    BUREAU_OVERDUE_AMOUNT,
    BUREAU_TOTAL_DEBT,
    BUREAU_TOTAL_CREDIT,
    BUREAU_DEBT_TO_CREDIT_RATIO
FROM dbo.gold_credit_risk_mart;


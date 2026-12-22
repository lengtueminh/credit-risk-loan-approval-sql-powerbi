-- Segments are illustrative portfolio thresholds, not a bank policy or calibrated PD.
CREATE VIEW vw_applications AS
SELECT r.*,
    substr(ApplicationDate, 1, 7) AS application_month,
    CASE WHEN CreditScore < 580 THEN '<580'
         WHEN CreditScore < 670 THEN '580-669'
         ELSE '670+' END AS credit_band,
    CASE WHEN TotalDebtToIncomeRatio < 0.36 THEN '<36%'
         WHEN TotalDebtToIncomeRatio < 0.43 THEN '36%-<43%'
         ELSE '43%+' END AS dti_band,
    CASE WHEN RiskScore < 45 THEN '<45'
         WHEN RiskScore < 55 THEN '45-<55'
         ELSE '55+' END AS risk_score_band,
    CASE WHEN AnnualIncome > 0 THEN LoanAmount * 1.0 / AnnualIncome END AS loan_to_income,
    CASE WHEN LoanApproved = 1 THEN LoanAmount ELSE 0 END AS approved_requested_amount
FROM raw_loans AS r;

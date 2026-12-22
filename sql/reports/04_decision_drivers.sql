-- Descriptive associations only; rejected applicants lack a subsequent outcome.
SELECT LoanApproved, COUNT(*) applications,
 ROUND(AVG(CreditScore),2) avg_credit_score,
 ROUND(AVG(RiskScore),2) avg_risk_score,
 ROUND(AVG(TotalDebtToIncomeRatio),4) avg_total_dti,
 ROUND(AVG(PreviousLoanDefaults * 1.0),4) prior_default_rate,
 ROUND(AVG(BankruptcyHistory * 1.0),4) bankruptcy_history_rate,
 ROUND(AVG(loan_to_income),4) avg_loan_to_income,
 ROUND(AVG(LoanAmount),2) avg_requested_amount
FROM vw_applications GROUP BY LoanApproved ORDER BY LoanApproved DESC;

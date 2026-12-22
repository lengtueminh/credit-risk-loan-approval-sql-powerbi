-- One row per CSV record; stable only while source row ordering is unchanged.
SELECT application_id, ApplicationDate, application_month, Age, EmploymentStatus, LoanPurpose,
 AnnualIncome, LoanAmount, LoanDuration, CreditScore, credit_band,
 TotalDebtToIncomeRatio, dti_band, RiskScore, risk_score_band,
 PreviousLoanDefaults, BankruptcyHistory, LoanApproved, approved_requested_amount, loan_to_income
FROM vw_applications;

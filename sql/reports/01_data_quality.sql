-- Zero counts indicate these particular checks passed; reconciliation is a diagnostic.
SELECT 'total_rows' AS check_name, COUNT(*) AS check_value FROM raw_loans
UNION ALL SELECT 'duplicate_key_groups_selected_fields', COUNT(*) FROM (SELECT COUNT(*) FROM raw_loans GROUP BY ApplicationDate, Age, AnnualIncome, CreditScore, LoanAmount, LoanDuration, RiskScore HAVING COUNT(*) > 1)
UNION ALL SELECT 'invalid_binary_flags', COUNT(*) FROM raw_loans WHERE LoanApproved NOT IN (0,1) OR PreviousLoanDefaults NOT IN (0,1) OR BankruptcyHistory NOT IN (0,1)
UNION ALL SELECT 'nonpositive_income_or_loan', COUNT(*) FROM raw_loans WHERE AnnualIncome <= 0 OR MonthlyIncome <= 0 OR LoanAmount <= 0
UNION ALL SELECT 'invalid_dates', COUNT(*) FROM raw_loans WHERE date(ApplicationDate) IS NULL
UNION ALL SELECT 'net_worth_differs_from_assets_minus_liabilities', COUNT(*) FROM raw_loans WHERE ABS(NetWorth - (TotalAssets - TotalLiabilities)) > 1
UNION ALL SELECT 'monthly_income_differs_from_annual_div_12', COUNT(*) FROM raw_loans WHERE ABS(MonthlyIncome - AnnualIncome / 12.0) > 1
UNION ALL SELECT 'dates_after_2026_12_22', COUNT(*) FROM raw_loans WHERE ApplicationDate > '2026-12-22';

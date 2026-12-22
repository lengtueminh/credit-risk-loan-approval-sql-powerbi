-- Dates extend into the future and are sequential: diagnostic only, not real vintage performance.
SELECT application_month, COUNT(*) applications, SUM(LoanApproved) approvals,
 ROUND(AVG(LoanApproved * 1.0),4) approval_rate,
 ROUND(AVG(RiskScore),2) avg_risk_score,
 ROUND(AVG(PreviousLoanDefaults * 1.0),4) prior_default_rate,
 SUM(approved_requested_amount) approved_requested_amount
FROM vw_applications GROUP BY application_month ORDER BY application_month;

SELECT COUNT(*) AS applications,
 SUM(LoanApproved) AS approved_applications,
 ROUND(1.0 * SUM(LoanApproved) / NULLIF(COUNT(*),0),4) AS approval_rate,
 SUM(LoanAmount) AS requested_amount,
 SUM(approved_requested_amount) AS approved_requested_amount,
 ROUND(AVG(RiskScore),2) AS avg_risk_score,
 ROUND(AVG(CASE WHEN LoanApproved=1 THEN RiskScore END),2) AS approved_avg_risk_score,
 ROUND(AVG(PreviousLoanDefaults * 1.0),4) AS prior_default_rate,
 ROUND(AVG(CASE WHEN LoanApproved=1 THEN PreviousLoanDefaults * 1.0 END),4) AS approved_prior_default_rate
FROM vw_applications;

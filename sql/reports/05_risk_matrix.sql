-- Credit x DTI heatmap, with count to identify small cells.
SELECT credit_band, dti_band, COUNT(*) applications, SUM(LoanApproved) approvals,
 ROUND(AVG(LoanApproved * 1.0),4) approval_rate,
 ROUND(AVG(PreviousLoanDefaults * 1.0),4) prior_default_rate,
 ROUND(AVG(RiskScore),2) avg_risk_score,
 SUM(approved_requested_amount) approved_requested_amount
FROM vw_applications GROUP BY credit_band, dti_band ORDER BY credit_band, dti_band;

WITH purpose AS (
 SELECT LoanPurpose, COUNT(*) applications, SUM(LoanApproved) approvals,
 SUM(approved_requested_amount) approved_requested_amount,
 AVG(PreviousLoanDefaults * 1.0) prior_default_rate, AVG(RiskScore) avg_risk_score
 FROM vw_applications GROUP BY LoanPurpose
)
SELECT *, ROUND(1.0 * approvals / NULLIF(applications,0),4) approval_rate,
 ROUND(1.0 * approved_requested_amount / NULLIF(SUM(approved_requested_amount) OVER (),0),4) approved_amount_share,
 DENSE_RANK() OVER (ORDER BY approved_requested_amount DESC) concentration_rank
FROM purpose ORDER BY concentration_rank;

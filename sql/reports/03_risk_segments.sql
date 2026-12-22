-- Long format supports one Power BI segment slicer; segment types overlap and must not be summed.
WITH segments AS (
 SELECT 'Credit score' AS segment_type, credit_band AS segment, LoanApproved, LoanAmount, RiskScore, PreviousLoanDefaults FROM vw_applications
 UNION ALL SELECT 'Total DTI', dti_band, LoanApproved, LoanAmount, RiskScore, PreviousLoanDefaults FROM vw_applications
 UNION ALL SELECT 'Risk score', risk_score_band, LoanApproved, LoanAmount, RiskScore, PreviousLoanDefaults FROM vw_applications
 UNION ALL SELECT 'Employment', EmploymentStatus, LoanApproved, LoanAmount, RiskScore, PreviousLoanDefaults FROM vw_applications
), grouped AS (
 SELECT segment_type, segment, COUNT(*) applications, SUM(LoanApproved) approvals,
 SUM(CASE WHEN LoanApproved=1 THEN LoanAmount ELSE 0 END) approved_requested_amount,
 AVG(RiskScore) avg_risk_score, AVG(PreviousLoanDefaults * 1.0) prior_default_rate
 FROM segments GROUP BY segment_type, segment
)
SELECT *, ROUND(1.0 * approvals / NULLIF(applications,0),4) approval_rate,
 ROUND(1.0 * applications / SUM(applications) OVER (PARTITION BY segment_type),4) share_within_segment_type
FROM grouped ORDER BY segment_type, segment;

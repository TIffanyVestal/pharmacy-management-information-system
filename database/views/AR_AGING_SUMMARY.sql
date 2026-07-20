CREATE OR REPLACE VIEW ar_aging_summary AS
SELECT ar_aging_detail.pat_last, ar_aging_detail.pat_first,
	SUM(CASE WHEN ar_aging_detail.ar_past_due = 'current'
    	THEN ar_aging_detail.ar_balance 
		ELSE 0 :: MONEY END) AS current_total,
	SUM(CASE WHEN ar_aging_detail.ar_past_due = '30'
    	THEN ar_aging_detail.ar_balance 
		ELSE 0 :: MONEY END) AS thirty_total,
	SUM(CASE WHEN ar_aging_detail.ar_past_due = '60'
    	THEN ar_aging_detail.ar_balance 
		ELSE 0 :: MONEY END) AS sixty_total,
	SUM(CASE WHEN ar_aging_detail.ar_past_due = '90'
    	THEN ar_aging_detail.ar_balance 
		ELSE 0 :: MONEY END) AS ninety_total,
	SUM(CASE WHEN ar_aging_detail.ar_past_due = '90+'
    	THEN ar_aging_detail.ar_balance 
		ELSE 0 :: MONEY END) AS ninety_plus_total
FROM ar_aging_detail
GROUP BY ar_aging_detail.pat_last, ar_aging_detail.pat_first
ORDER BY ar_aging_detail.pat_last, ar_aging_detail.pat_first;
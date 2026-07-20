CREATE OR REPLACE VIEW ar_aging_detail AS
SELECT
	pat_phi.pat_last,
	pat_phi.pat_first,
	ar_invoices.ar_inv_num,
	ar_invoices.ar_balance,
	ar_invoices.ar_inv_date,
	ar_invoices.ar_due_date,
	(CURRENT_DATE - ar_invoices.ar_due_date) AS ar_days_aged,
	CASE
		WHEN (CURRENT_DATE - ar_invoices.ar_due_date) BETWEEN 1 AND 30 THEN '30'
		WHEN (CURRENT_DATE - ar_invoices.ar_due_date) BETWEEN 31 AND 60 THEN '60'
		WHEN (CURRENT_DATE - ar_invoices.ar_due_date) BETWEEN 61 AND 90 THEN '90'
		ELSE '90+'
	END AS ar_past_due

FROM ar_invoices
JOIN patients ON patients.pat_id = ar_invoices.pat_id
JOIN pat_phi ON pat_phi.pat_id = patients.pat_id
WHERE (CURRENT_DATE - ar_invoices.ar_due_date) > 0
AND ar_invoices.ar_balance <> 0 :: MONEY
ORDER BY (CURRENT_DATE - ar_invoices.ar_due_date) ASC;
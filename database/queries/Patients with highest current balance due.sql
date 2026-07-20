SELECT
	pat_phi.pat_last,
	pat_phi.pat_first,
	SUM(ar_invoices.ar_balance) AS total_balance_due
FROM ar_invoices
JOIN patients ON patients.pat_id = ar_invoices.pat_id
JOIN pat_phi ON pat_phi.pat_id = patients.pat_id
WHERE ar_invoices.ar_balance <> 0 :: MONEY
GROUP BY
	pat_phi.pat_last,
	pat_phi.pat_first
ORDER BY total_balance_due DESC
LIMIT 10;

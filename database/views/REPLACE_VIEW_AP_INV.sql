CREATE OR REPLACE VIEW ap_invoices_due_soon AS
SELECT
	ap_inv_id,
	vendor_id,
	ap_inv_date,
	ap_inv_due,
	ap_inv_amt,
	ap_pd_amt,
	ap_pd_date,
	ap_status,
	pbl_net_terms,
	pbl_statement_date
FROM ap_invoices
WHERE ap_inv_due BETWEEN CURRENT_DATE
	AND CURRENT_DATE + INTERVAL '30 days'
ORDER BY ap_inv_due;
SELECT
	ar_invoices.ar_inv_num,
	pat_phi.pat_last,
	pat_phi.pat_first,
	ar_invoices.ar_inv_date,
	ar_payments.pmt_date,
	(ar_payments.pmt_date - ar_invoices.ar_inv_date) AS days_to_payment,
	ar_payments.pmt_amt
FROM ar_payments
JOIN ar_invoices ON ar_invoices.ar_inv_id = ar_payments.ar_inv_id
JOIN patients ON patients.pat_id = ar_invoices.pat_id
JOIN pat_phi ON pat_phi.pat_id = patients.pat_id
ORDER BY days_to_payment DESC;

SELECT
	vendors.vendor_name,
	vendors.pay_priority,
	ap_invoices.ap_inv_id,
	ap_invoices.ap_inv_due,
	(ap_invoices.ap_inv_amt - ap_invoices.ap_pd_amt) AS amount_still_owed,
	SUM(ap_invoices.ap_inv_amt - ap_invoices.ap_pd_amt) OVER () AS total_due_next_7_days
FROM ap_invoices
JOIN vendors ON vendors.vendor_id = ap_invoices.vendor_id
WHERE ap_invoices.ap_inv_due BETWEEN CURRENT_DATE
	AND CURRENT_DATE + INTERVAL '7 days'
AND (ap_invoices.ap_inv_amt - ap_invoices.ap_pd_amt) <> 0 :: MONEY
ORDER BY
	vendors.pay_priority ASC,
	ap_invoices.ap_inv_due ASC;

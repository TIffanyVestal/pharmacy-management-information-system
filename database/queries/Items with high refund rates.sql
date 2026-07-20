SELECT
	items.item_name,
	COUNT(ar_lines.lineitem_id) AS total_sales_lines,
	COUNT(ar_payments.ar_pmt_id) FILTER (
		WHERE ar_payments.ar_pmt_type ILIKE '%refund%'
		OR ar_payments.pmt_amt < 0 :: MONEY) AS refund_count,
	ROUND(COUNT(ar_payments.ar_pmt_id) FILTER (
	            WHERE ar_payments.ar_pmt_type ILIKE '%refund%'
		OR ar_payments.pmt_amt < 0 :: MONEY) :: NUMERIC /
		NULLIF(COUNT(ar_lines.lineitem_id), 0), 2) AS refund_rate
FROM ar_lines
JOIN items ON items.item_id = ar_lines.item_id
JOIN ar_invoices ON ar_invoices.ar_inv_id = ar_lines.ar_inv_id
LEFT JOIN ar_payments ON ar_payments.ar_inv_id = ar_invoices.ar_inv_id
GROUP BY items.item_name
ORDER BY refund_rate DESC;

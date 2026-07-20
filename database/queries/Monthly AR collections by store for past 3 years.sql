SELECT
	locations.loc_name,
	DATE_TRUNC('month', ar_payments.pmt_date) :: DATE AS payment_month,
	SUM(ar_payments.pmt_amt) AS monthly_collections
FROM ar_payments
JOIN patients ON patients.pat_id = ar_payments.pat_id
JOIN locations ON locations.loc_id = patients.loc_id
WHERE ar_payments.pmt_date >= CURRENT_DATE - INTERVAL '3 years'
GROUP BY
	locations.loc_name,
	DATE_TRUNC('month', ar_payments.pmt_date)
ORDER BY
	payment_month,
	locations.loc_name;

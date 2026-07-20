DELETE FROM ar_invoices
WHERE pat_id = 'PP00033'
AND ar_inv_date = '2026-04-18'
AND ar_amt_due = 300.00::MONEY;
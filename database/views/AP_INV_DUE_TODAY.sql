CREATE VIEW ap_invoices_due_today AS
SELECT *
FROM ap_invoices
WHERE ap_inv_due = CURRENT_DATE;
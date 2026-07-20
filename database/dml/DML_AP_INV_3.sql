ALTER TABLE ap_invoices
ADD COLUMN IF NOT EXISTS pbl_statement_date DATE;

UPDATE ap_invoices
SET pbl_statement_date = (DATE_TRUNC('month', ap_inv_date) + INTERVAL '1 month') :: DATE;

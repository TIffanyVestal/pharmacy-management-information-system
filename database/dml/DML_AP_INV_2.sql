BEGIN;

ALTER TABLE ap_invoices
ADD COLUMN IF NOT EXISTS pbl_net_terms INTEGER;

UPDATE ap_invoices
SET pbl_net_terms = ap_inv_due - ap_inv_date;

COMMIT;
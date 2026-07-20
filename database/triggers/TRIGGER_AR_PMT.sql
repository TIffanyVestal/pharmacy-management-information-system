CREATE OR REPLACE FUNCTION update_invoice_payment()
RETURNS TRIGGER AS $$
BEGIN
	UPDATE ar_invoices
	SET ar_amt_pd = ar_amt_pd + NEW.pmt_amt
	WHERE ar_inv_id = NEW.ar_inv_id;

	RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_invoice
AFTER INSERT ON ar_payments
FOR EACH ROW
EXECUTE FUNCTION update_invoice_payment();
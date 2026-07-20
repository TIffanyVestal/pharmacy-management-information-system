BEGIN;

CREATE TEMPORARY TABLE ap_due_updates(ap_inv_id TEXT, pbl_net_terms TEXT, pay_priority TEXT,
	pbl_statement_date TEXT);

INSERT INTO ap_due_updates(ap_inv_id, pbl_net_terms, pay_priority, pbl_statement_date)
SELECT
	ap_invoices.ap_inv_id,
	ap_invoices.pbl_net_terms :: TEXT,
	vendors.pay_priority :: TEXT,
	ap_invoices.pbl_statement_date :: TEXT
FROM ap_invoices
JOIN vendors
	ON ap_invoices.vendor_id = vendors.vendor_id;

-- NET 15 vendors

UPDATE ap_invoices
SET ap_inv_due = (ap_due_updates.pbl_statement_date :: DATE + INTERVAL '10 days') :: DATE
FROM ap_due_updates
WHERE ap_invoices.ap_inv_id = ap_due_updates.ap_inv_id
AND ap_due_updates.pbl_net_terms = '15'
AND ap_due_updates.pay_priority = '1';

UPDATE ap_invoices
SET ap_inv_due = (ap_due_updates.pbl_statement_date :: DATE + INTERVAL '14 days') :: DATE
FROM ap_due_updates
WHERE ap_invoices.ap_inv_id = ap_due_updates.ap_inv_id
AND ap_due_updates.pbl_net_terms = '15'
AND ap_due_updates.pay_priority = '2';

UPDATE ap_invoices
SET ap_inv_due = (ap_due_updates.pbl_statement_date :: DATE + INTERVAL '20 days') :: DATE
FROM ap_due_updates
WHERE ap_invoices.ap_inv_id = ap_due_updates.ap_inv_id
AND ap_due_updates.pbl_net_terms = '15'
AND ap_due_updates.pay_priority = '3';

-- NET 30 and NET 45 vendors

UPDATE ap_invoices
SET ap_inv_due = (ap_due_updates.pbl_statement_date :: DATE + INTERVAL '14 days') :: DATE
FROM ap_due_updates
WHERE ap_invoices.ap_inv_id = ap_due_updates.ap_inv_id
AND ap_due_updates.pbl_net_terms IN ('30', '45')
AND ap_due_updates.pay_priority = '1';

UPDATE ap_invoices
SET ap_inv_due = (ap_due_updates.pbl_statement_date :: DATE + INTERVAL '28 days') :: DATE
FROM ap_due_updates
WHERE ap_invoices.ap_inv_id = ap_due_updates.ap_inv_id
AND ap_due_updates.pbl_net_terms IN ('30', '45')
AND ap_due_updates.pay_priority = '2';

UPDATE ap_invoices
SET ap_inv_due = (ap_due_updates.pbl_statement_date :: DATE + INTERVAL '36 days') :: DATE
FROM ap_due_updates
WHERE ap_invoices.ap_inv_id = ap_due_updates.ap_inv_id
AND ap_due_updates.pbl_net_terms IN ('30', '45')
AND ap_due_updates.pay_priority = '3';

-- NET 60 vendors

UPDATE ap_invoices
SET ap_inv_due = (ap_due_updates.pbl_statement_date :: DATE + INTERVAL '36 days') :: DATE
FROM ap_due_updates
WHERE ap_invoices.ap_inv_id = ap_due_updates.ap_inv_id
AND ap_due_updates.pbl_net_terms = '60'
AND ap_due_updates.pay_priority = '1';

UPDATE ap_invoices
SET ap_inv_due = (ap_due_updates.pbl_statement_date :: DATE + INTERVAL '44 days') :: DATE
FROM ap_due_updates
WHERE ap_invoices.ap_inv_id = ap_due_updates.ap_inv_id
AND ap_due_updates.pbl_net_terms = '60'
AND ap_due_updates.pay_priority = '2';

UPDATE ap_invoices
SET ap_inv_due = (ap_due_updates.pbl_statement_date :: DATE + INTERVAL '58 days') :: DATE
FROM ap_due_updates
WHERE ap_invoices.ap_inv_id = ap_due_updates.ap_inv_id
AND ap_due_updates.pbl_net_terms = '60'
AND ap_due_updates.pay_priority = '3';

DROP TABLE ap_due_updates;

COMMIT;
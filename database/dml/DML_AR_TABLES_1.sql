-- these transactions rely on each other through foreign key relationships so I thought
--it made more sense to group them together in a single transaction for the AR department. 

BEGIN;

INSERT INTO ar_invoices (pat_id, ar_inv_date, ar_terms, ar_amt_due, ar_due_date, ar_amt_pd, ar_inv_num)
VALUES ('PP00029', '2026-04-22', 'NET30', 84.50::MONEY, '2026-05-22', 0.00::MONEY, 'INV-2026-004201');

UPDATE ar_invoices
SET ar_due_date = '2026-05-29'
WHERE ar_inv_num = 'INV-2026-004201';


INSERT INTO ar_lines (ar_inv_id, item_id, item_unit_price, item_qty, ar_line_price)
VALUES ((SELECT ar_inv_id FROM ar_invoices WHERE ar_inv_num = 'INV-2026-004201'),
        12, 14.50::MONEY, 2, 29.00::MONEY);

UPDATE ar_lines
SET item_qty = 3,
	ar_line_price = 43.50::MONEY
WHERE ar_inv_id = (SELECT ar_inv_id FROM ar_invoices WHERE ar_inv_num = 'INV-2026-004201')
AND item_id = 12;



INSERT INTO line_details (lineitem_id, inv_lot_id)
VALUES ((SELECT lineitem_id FROM ar_lines WHERE ar_inv_id = (SELECT ar_inv_id FROM ar_invoices
        WHERE ar_inv_num = 'INV-2026-004201') AND item_id = 12),
        14);

UPDATE line_details
SET inv_lot_id = 15
WHERE lineitem_id = (SELECT lineitem_id FROM ar_lines WHERE ar_inv_id = (SELECT ar_inv_id FROM ar_invoices
        WHERE ar_inv_num = 'INV-2026-004201') AND item_id = 12)
AND inv_lot_id = 14;



INSERT INTO ar_payments (pmt_date, pmt_amt, pat_id, ar_inv_id, ar_pmt_type, ar_check_num)
VALUES ('2026-04-28', 20.00::MONEY, 'PP00029',
        (SELECT ar_inv_id FROM ar_invoices WHERE ar_inv_num = 'INV-2026-004201'),
        'check', '10482');

UPDATE ar_payments
SET ar_check_num = '10482A'
WHERE ar_inv_id = (SELECT ar_inv_id FROM ar_invoices WHERE ar_inv_num = 'INV-2026-004201')
AND ar_check_num = '10482';

COMMIT;
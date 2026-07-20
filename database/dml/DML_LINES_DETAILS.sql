BEGIN;

UPDATE ar_lines
SET item_qty = 3,
	ar_line_price = 43.50::MONEY
WHERE ar_inv_id = (SELECT ar_inv_id FROM ar_invoices WHERE ar_inv_num = 'INV-2026-004201')
AND item_id = 12;
 
UPDATE line_details
SET inv_lot_id = 15
WHERE lineitem_id = (SELECT lineitem_id FROM ar_lines WHERE ar_inv_id = (SELECT ar_inv_id FROM ar_invoices
        WHERE ar_inv_num = 'INV-2026-004201') AND item_id = 12)
AND inv_lot_id = 14;

UPDATE ar_lines
SET item_qty = 2,
	ar_line_price = 18.00::MONEY
WHERE ar_inv_id = (SELECT ar_inv_id FROM ar_invoices WHERE ar_inv_num = 'INV-2026-004201')
AND item_id = 8;

UPDATE line_details
SET inv_lot_id = 9
WHERE lineitem_id = (SELECT lineitem_id FROM ar_lines WHERE ar_inv_id = (SELECT ar_inv_id FROM ar_invoices
        WHERE ar_inv_num = 'INV-2026-004201') AND item_id = 8)
AND inv_lot_id = 7;

COMMIT;

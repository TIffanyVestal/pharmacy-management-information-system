ROLLBACK;

BEGIN;

CREATE TEMPORARY TABLE pp_updates (pat_id TEXT, pat_first TEXT, pat_last TEXT,
									pat_dob TEXT, pat_phone TEXT, pat_email TEXT, loc_id TEXT);

CREATE TEMPORARY TABLE ltc_updates (pat_id TEXT, pat_first TEXT, pat_last TEXT,
									pat_dob TEXT, pat_phone TEXT, pat_email TEXT, loc_id TEXT);

CREATE TEMPORARY TABLE ar_invoices_updated(ar_inv_num TEXT, pat_id TEXT, ar_inv_date TEXT, ar_terms TEXT,
										ar_amt_due TEXT, ar_due_date TEXT, ar_amt_pd TEXT);

CREATE TEMPORARY TABLE ar_lines_updated(ar_inv_num TEXT, item_sku TEXT, item_unit_price TEXT,
										item_qty TEXT, ar_line_price TEXT);

CREATE TEMPORARY TABLE line_details_updated(ar_inv_num TEXT, item_sku TEXT, lot_num TEXT);

CREATE TEMPORARY TABLE ar_payments_updated(pmt_date TEXT, pmt_amt TEXT, pat_id TEXT, ar_inv_num TEXT,
											ar_pmt_type TEXT, ar_check_num TEXT);

COPY pp_updates
FROM 'C:/CAPSTONE1/pp_patients.csv'
WITH (FORMAT CSV, HEADER);

COPY ltc_updates
FROM 'C:/CAPSTONE1/ltc_patients.csv'
WITH (FORMAT CSV, HEADER);

COPY ar_invoices_updated(ar_inv_num, pat_id, ar_inv_date, ar_terms, ar_amt_due, ar_due_date, ar_amt_pd)
FROM 'C:/CAPSTONE1/DATA_AR_INVOICES.csv'
WITH (FORMAT CSV, HEADER);

COPY ar_lines_updated(ar_inv_num, item_sku, item_unit_price, item_qty, ar_line_price)
FROM 'C:/CAPSTONE1/DATA_AR_LINES.csv'
WITH (FORMAT CSV, HEADER);

COPY line_details_updated(ar_inv_num, item_sku, lot_num)
FROM 'C:/CAPSTONE1/DATA_LINE_DETAILS.csv'
WITH (FORMAT CSV, HEADER);

COPY ar_payments_updated(pmt_date, pmt_amt, pat_id, ar_inv_num, ar_pmt_type, ar_check_num)
FROM 'C:/CAPSTONE1/DATA_AR_PAYMENTS.csv'
WITH (FORMAT CSV, HEADER);

-- patients (PRIVATE PAY)

INSERT INTO patients (pat_id, loc_id, pat_type)
SELECT
	pat_id :: VARCHAR(50),
	loc_id :: BIGINT,
	'PRIVATE_PAY'
FROM pp_updates
WHERE NOT EXISTS(
	SELECT 1
	FROM patients
	WHERE patients.pat_id = pp_updates.pat_id);

UPDATE patients
SET pat_type = 'BOTH'
WHERE pat_type = 'LTC'
	AND pat_id IN (
		SELECT pat_id
		FROM pp_updates);

-- patients (LTC)

INSERT INTO patients (pat_id, loc_id, pat_type)
SELECT
	pat_id :: VARCHAR(50),
	loc_id :: BIGINT,
	'LTC'
FROM ltc_updates
WHERE NOT EXISTS(
	SELECT 1
	FROM patients
	WHERE patients.pat_id = ltc_updates.pat_id);

UPDATE patients
SET pat_type = 'BOTH'
WHERE pat_type = 'PRIVATE_PAY'
	AND pat_id IN (
		SELECT pat_id
		FROM ltc_updates);

-- pat_phi

INSERT INTO pat_phi (pat_id, pat_first, pat_last, pat_dob, pat_phone, pat_email)
SELECT
	pat_id :: VARCHAR(50),
	pat_first :: VARCHAR(50),
	pat_last :: VARCHAR(50),
	pat_dob :: DATE,
	pat_phone :: CHAR(10),
	pat_email :: VARCHAR(100)
FROM pp_updates
ON CONFLICT (pat_id) DO NOTHING;

INSERT INTO pat_phi (pat_id, pat_first, pat_last, pat_dob, pat_phone, pat_email)
SELECT
	pat_id :: VARCHAR(50),
	pat_first :: VARCHAR(50),
	pat_last :: VARCHAR(50),
	pat_dob :: DATE,
	pat_phone :: CHAR(10),
	pat_email :: VARCHAR(100)
FROM ltc_updates
ON CONFLICT (pat_id) DO NOTHING;

-- ar_invoices

INSERT INTO ar_invoices (ar_inv_num, pat_id, ar_inv_date, ar_terms, ar_amt_due, ar_due_date, ar_amt_pd)
SELECT
	ar_inv_num :: VARCHAR(25),
	pat_id :: VARCHAR(50),
	ar_inv_date :: DATE,
	ar_terms :: VARCHAR(10),
	ar_amt_due :: MONEY,
	ar_due_date :: DATE,
	ar_amt_pd :: MONEY
FROM ar_invoices_updated
WHERE ar_inv_num IS NOT NULL
AND pat_id IS NOT NULL
AND NOT EXISTS(
	SELECT 1
	FROM ar_invoices
	WHERE ar_invoices.ar_inv_num = ar_invoices_updated.ar_inv_num);

-- ar_lines

INSERT INTO ar_lines (ar_inv_id, item_id, item_unit_price, item_qty, ar_line_price)
SELECT
	(SELECT ar_inv_id FROM ar_invoices WHERE ar_inv_num = ar_lines_updated.ar_inv_num),
	(SELECT item_id FROM items WHERE item_sku = ar_lines_updated.item_sku),
	item_unit_price :: MONEY,
	item_qty :: INTEGER,
	ar_line_price :: MONEY
FROM ar_lines_updated
WHERE ar_inv_num IS NOT NULL
AND item_sku IS NOT NULL
AND NOT EXISTS(
	SELECT 1
	FROM ar_lines
	WHERE ar_inv_id = (SELECT ar_inv_id FROM ar_invoices WHERE ar_inv_num = ar_lines_updated.ar_inv_num)
	AND item_id = (SELECT item_id FROM items WHERE item_sku = ar_lines_updated.item_sku)
	AND item_unit_price = ar_lines_updated.item_unit_price :: MONEY
	AND item_qty = ar_lines_updated.item_qty :: INTEGER
	AND ar_line_price = ar_lines_updated.ar_line_price :: MONEY);

-- line_details

INSERT INTO line_details (lineitem_id, inv_lot_id)
SELECT
	(SELECT al.lineitem_id
	 FROM ar_lines al
	 WHERE al.ar_inv_id = (SELECT ar_inv_id FROM ar_invoices WHERE ar_inv_num = line_details_updated.ar_inv_num)
	 AND al.item_id = (SELECT item_id FROM items WHERE item_sku = line_details_updated.item_sku)
	 ORDER BY al.lineitem_id
	 LIMIT 1),
	(SELECT inv_lot_id
	 FROM inventory_lots
	 WHERE lot_num = line_details_updated.lot_num
	 AND item_id = (SELECT item_id FROM items WHERE item_sku = line_details_updated.item_sku)
	 ORDER BY inv_lot_id
	 LIMIT 1)
FROM line_details_updated
WHERE ar_inv_num IS NOT NULL
AND item_sku IS NOT NULL
AND lot_num IS NOT NULL;

-- ar_payments

INSERT INTO ar_payments (pmt_date, pmt_amt, pat_id, ar_inv_id, ar_pmt_type, ar_check_num)
SELECT
	pmt_date :: DATE,
	pmt_amt :: MONEY,
	pat_id :: VARCHAR(50),
	(SELECT ar_inv_id FROM ar_invoices WHERE ar_inv_num = ar_payments_updated.ar_inv_num),
	ar_pmt_type :: VARCHAR(20),
	ar_check_num :: VARCHAR(10)
FROM ar_payments_updated
WHERE pmt_date IS NOT NULL
AND pat_id IS NOT NULL
AND ar_inv_num IS NOT NULL;

DROP TABLE pp_updates;
DROP TABLE ltc_updates;
DROP TABLE ar_invoices_updated;
DROP TABLE ar_lines_updated;
DROP TABLE line_details_updated;
DROP TABLE ar_payments_updated;

COMMIT;
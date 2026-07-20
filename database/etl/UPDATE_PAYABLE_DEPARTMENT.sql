ROLLBACK;

BEGIN;

CREATE TEMPORARY TABLE vendors_updated(vendor_id TEXT, vendor_name TEXT, vendor_terms TEXT,
	vendor_limit TEXT, pay_priority TEXT, ap_contact_person TEXT, vendor_phone TEXT,
	vendor_email TEXT, vendor_w9 TEXT, vendor_active TEXT);

CREATE TEMPORARY TABLE items_updated("Item Name" TEXT, "Alternate Name" TEXT,
	"Price" TEXT, "Price Type" TEXT, "SKU" TEXT, "Item UPC" TEXT,
	"Item NDC" TEXT, "Item Type" TEXT);

CREATE TEMPORARY TABLE ap_invoices_updated(ap_inv_id TEXT, vendor_id TEXT, ap_inv_date TEXT,
	ap_inv_due TEXT, ap_inv_amt TEXT, ap_pd_amt TEXT, ap_pd_date TEXT, ap_status TEXT);

CREATE TEMPORARY TABLE lots_updated(vendor_id TEXT, item_id TEXT, loc_id TEXT, lot_num TEXT,
	exp_date TEXT, lot_qty TEXT, order_date TEXT, recv_date TEXT, cost_per_unit TEXT);

COPY vendors_updated(vendor_id, vendor_name, vendor_terms, vendor_limit, pay_priority,
	ap_contact_person, vendor_phone, vendor_email, vendor_w9, vendor_active)
FROM 'C:/CAPSTONE1/pharm_vendors.csv'
WITH (FORMAT CSV, HEADER);

COPY items_updated("Item Name", "Alternate Name", "Price", "Price Type",
	"SKU", "Item UPC", "Item NDC", "Item Type")
FROM 'C:/CAPSTONE1/ITEMS_INVENTORY.csv'
WITH (FORMAT CSV, HEADER);

COPY ap_invoices_updated(ap_inv_id, vendor_id, ap_inv_date, ap_inv_due,
	ap_inv_amt, ap_pd_amt, ap_pd_date, ap_status)
FROM 'C:/CAPSTONE1/ap_invoices.csv'
WITH (FORMAT CSV, HEADER);

COPY lots_updated(vendor_id, item_id, loc_id, lot_num, exp_date, lot_qty,
	order_date, recv_date, cost_per_unit)
FROM 'C:/CAPSTONE1/inventory_lots.csv'
WITH (FORMAT CSV, HEADER);

INSERT INTO vendors(vendor_id, vendor_name, vendor_terms, vendor_limit, pay_priority,
	ap_contact_person, vendor_phone, vendor_email, vendor_w9, vendor_active)
SELECT
	vendor_id :: BIGINT,
	vendor_name :: VARCHAR(200),
	vendor_terms :: VARCHAR(10),
	vendor_limit :: MONEY,
	pay_priority :: SMALLINT,
	ap_contact_person :: VARCHAR(100),
	vendor_phone :: CHAR(14),
	vendor_email :: VARCHAR(200),
	NULL,
	vendor_active :: BOOLEAN
FROM vendors_updated
WHERE vendor_id IS NOT NULL
ON CONFLICT (vendor_id) DO NOTHING;

INSERT INTO items(item_sku, item_name, item_upc, item_price, item_ndc, item_type)
SELECT
	"SKU" :: VARCHAR(50),
	COALESCE(NULLIF("Item Name", ' '), 'UNKNOWN'),
	"Item UPC" :: VARCHAR(12),
	CAST(CAST("Price" AS NUMERIC) AS MONEY),
	"Item NDC" :: CHAR(11),
	"Item Type" :: VARCHAR(50)
FROM items_updated
WHERE "SKU" IS NOT NULL
ON CONFLICT (item_sku) DO NOTHING;

INSERT INTO ap_invoices(ap_inv_id, vendor_id, ap_inv_date, ap_inv_due,
	ap_inv_amt, ap_pd_amt, ap_pd_date, ap_status)
SELECT
	ap_inv_id :: VARCHAR(50),
	vendor_id :: BIGINT,
	ap_inv_date :: DATE,
	ap_inv_due :: DATE,
	ap_inv_amt :: MONEY,
	ap_pd_amt :: MONEY,
	NULLIF(ap_pd_date, '') :: DATE,
	ap_status :: VARCHAR(20)
FROM ap_invoices_updated
WHERE NOT EXISTS(
	SELECT 1
	FROM ap_invoices
	WHERE ap_invoices.ap_inv_id = ap_invoices_updated.ap_inv_id);

UPDATE ap_invoices
SET pbl_net_terms =
	CASE
		WHEN vendors.vendor_terms LIKE 'NET%' THEN REPLACE(vendors.vendor_terms, 'NET', '') :: INTEGER
		WHEN vendors.vendor_terms = 'COD' THEN 0
		ELSE NULL
	END
FROM vendors
WHERE ap_invoices.vendor_id = vendors.vendor_id;

UPDATE ap_invoices
SET pbl_statement_date = (DATE_TRUNC('month', ap_inv_date) + INTERVAL '1 month') :: DATE;

INSERT INTO inventory_lots(vendor_id, item_id, loc_id, lot_num, exp_date, lot_qty,
	order_date, recv_date, cost_per_unit)
SELECT
	vendor_id :: BIGINT,
	item_id :: BIGINT,
	loc_id :: BIGINT,
	lot_num :: VARCHAR(50),
	exp_date :: DATE,
	lot_qty :: INTEGER,
	order_date :: DATE,
	recv_date :: DATE,
	cost_per_unit :: MONEY
FROM lots_updated
WHERE NOT EXISTS(
	SELECT 1
	FROM inventory_lots
	WHERE inventory_lots.vendor_id = lots_updated.vendor_id :: BIGINT
	AND inventory_lots.item_id = lots_updated.item_id :: BIGINT
	AND inventory_lots.loc_id = lots_updated.loc_id :: BIGINT
	AND inventory_lots.lot_num = lots_updated.lot_num :: VARCHAR(50));

DROP TABLE vendors_updated;
DROP TABLE items_updated;
DROP TABLE ap_invoices_updated;
DROP TABLE lots_updated;

COMMIT;
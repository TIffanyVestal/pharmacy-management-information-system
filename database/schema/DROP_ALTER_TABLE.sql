DROP TABLE vendors CASCADE;

CREATE TABLE vendors (
	vendor_id BIGINT PRIMARY KEY,
	vendor_name VARCHAR(200) NOT NULL,
	vendor_terms VARCHAR(10),
	vendor_limit MONEY,
	pay_priority SMALLINT CHECK(pay_priority BETWEEN 1 AND 3),
	ap_contact_person VARCHAR(100),
	vendor_phone CHAR(14),
	vendor_email VARCHAR(200),
	vendor_w9 BYTEA,
	vendor_active BOOLEAN);

ALTER TABLE ap_invoices ADD CONSTRAINT apinv_vendor_fkey
 FOREIGN KEY (vendor_id) REFERENCES vendors(vendor_id)
	ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE inventory_lots ADD CONSTRAINT invlot_vendor_fkey
 FOREIGN KEY (vendor_id) REFERENCES vendors(vendor_id)
	ON UPDATE CASCADE ON DELETE RESTRICT;
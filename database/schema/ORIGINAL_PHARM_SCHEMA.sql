CREATE TABLE locations (
	loc_id BIGSERIAL PRIMARY KEY,
	loc_name VARCHAR(100) NOT NULL);
	
CREATE TABLE patients (
	pat_id VARCHAR(50) PRIMARY KEY,
	loc_id BIGINT REFERENCES locations(loc_id)
		ON UPDATE CASCADE ON DELETE RESTRICT,
	pat_type VARCHAR(25) NOT NULL
		CHECK (pat_type IN ('PRIVATE_PAY', 'LTC', 'BOTH')));

CREATE TABLE pat_phi (
	pat_id VARCHAR(50) PRIMARY KEY REFERENCES patients(pat_id)
		ON UPDATE CASCADE ON DELETE CASCADE,
	pat_first VARCHAR(50) NOT NULL,
	pat_last VARCHAR(50) NOT NULL,
	pat_dob DATE,
	pat_phone CHAR(10),
	pat_email VARCHAR(100));

CREATE TABLE vendors (
	vendor_id BIGSERIAL PRIMARY KEY,
	vendor_name VARCHAR(200) NOT NULL,
	vendor_terms VARCHAR(10),
	vendor_limit MONEY,
	pay_priority SMALLINT CHECK(pay_priority BETWEEN 1 AND 3),
	ap_contact_person VARCHAR(100),
	vendor_phone CHAR(14),
	vendor_email VARCHAR(200),
	vendor_w9 BYTEA,
	vendor_active BOOLEAN);

CREATE TABLE items (
	item_id BIGSERIAL PRIMARY KEY,
	item_sku VARCHAR(50) UNIQUE,
	item_name VARCHAR(100) NOT NULL,
	item_upc VARCHAR(12),
	item_cost MONEY,
	item_price MONEY,
	item_ndc CHAR(11),
	item_type VARCHAR(50) NOT NULL
   		CHECK (item_type IN ('RX', 'OTC', 'HOME', 'CARE', 'EQUIPT', 'CANDY', 
	          'SUPPLIES', 'BABY', 'SEASONAL')));

CREATE TABLE ap_invoices (
	ap_inv_id VARCHAR(50) PRIMARY KEY,
	vendor_id BIGINT REFERENCES vendors(vendor_id)
		ON UPDATE CASCADE ON DELETE RESTRICT,
	ap_inv_date DATE NOT NULL,
	ap_inv_due DATE,
	ap_inv_amt MONEY NOT NULL,
	ap_pd_amt MONEY NOT NULL DEFAULT 0::MONEY CHECK (ap_pd_amt >= 0::MONEY), 
 	ap_pd_date DATE,
	ap_status VARCHAR(20) NOT NULL DEFAULT 'open'
		CHECK (ap_status IN ('open', 'paid', 'partially paid', 'past_due')));

CREATE TABLE ar_invoices (
	ar_inv_id BIGSERIAL PRIMARY KEY,
	pat_id VARCHAR(50) REFERENCES patients(pat_id)
		ON UPDATE CASCADE ON DELETE RESTRICT,
	ar_inv_date DATE NOT NULL,
	ar_terms VARCHAR(10),
	ar_amt_due MONEY NOT NULL,
	ar_due_date DATE NOT NULL,
	ar_amt_pd MONEY NOT NULL DEFAULT 0::MONEY,
	ar_balance MONEY NOT NULL
		GENERATED ALWAYS AS (ar_amt_due - ar_amt_pd) STORED);

CREATE TABLE ar_lines (
	lineitem_id BIGSERIAL PRIMARY KEY,
	ar_inv_id BIGINT REFERENCES ar_invoices(ar_inv_id)
		ON UPDATE CASCADE ON DELETE CASCADE,
	item_id BIGINT REFERENCES items(item_id)
		ON UPDATE CASCADE ON DELETE RESTRICT,
	item_unit_price MONEY CHECK (item_unit_price >= 0::MONEY),
	item_qty INTEGER CHECK (item_qty >= 0),
	ar_line_price NUMERIC(15,2) NOT NULL);

CREATE TABLE ar_payments (
	ar_pmt_id BIGSERIAL PRIMARY KEY,
	pmt_date DATE NOT NULL,
	pmt_amt MONEY NOT NULL,
	pat_id VARCHAR(50) REFERENCES patients(pat_id)
		ON UPDATE CASCADE ON DELETE RESTRICT,
	ar_inv_id BIGINT REFERENCES ar_invoices(ar_inv_id)
		ON UPDATE CASCADE ON DELETE RESTRICT,
	ar_pmt_type VARCHAR(20) NOT NULL
		CHECK (ar_pmt_type IN ('check', 'debit', 'credit', 'cash')),
	ar_check_num VARCHAR(10));

CREATE INDEX patient_payments_indx ON ar_payments(ar_check_num);

CREATE TABLE inventory_lots (
	inv_lot_id BIGSERIAL PRIMARY KEY,
	vendor_id BIGINT REFERENCES vendors(vendor_id)
		ON UPDATE CASCADE ON DELETE RESTRICT, 
	item_id BIGINT REFERENCES items(item_id)
		ON UPDATE CASCADE ON DELETE RESTRICT,
	loc_id BIGINT REFERENCES locations(loc_id)
		ON UPDATE CASCADE ON DELETE RESTRICT,
	lot_num VARCHAR(50) NOT NULL,
	exp_date DATE,
	lot_qty INTEGER NOT NULL DEFAULT 0 CHECK (lot_qty >= 0),
	order_date DATE,
	recv_date DATE);

CREATE TABLE item_sales (
	sale_id BIGSERIAL PRIMARY KEY,
	transx_id VARCHAR(50) NOT NULL,
	item_id BIGINT NOT NULL REFERENCES items(item_id)
		ON UPDATE CASCADE ON DELETE RESTRICT,
	loc_id BIGINT REFERENCES locations(loc_id)
		ON UPDATE CASCADE ON DELETE RESTRICT,
	sale_date DATE NOT NULL,
	qty_sold INTEGER NOT NULL CHECK (qty_sold >= 0),
	gross_sales MONEY NOT NULL,
	net_sales MONEY NOT NULL,
	discounts MONEY NOT NULL DEFAULT 0::MONEY,
	refunds MONEY NOT NULL DEFAULT 0::MONEY,
		UNIQUE(item_id, loc_id, sale_date));

CREATE TABLE stock_tracker (
	count_id BIGSERIAL PRIMARY KEY,
	item_id BIGINT REFERENCES items(item_id)
		ON UPDATE CASCADE ON DELETE CASCADE,
	loc_id BIGINT REFERENCES locations(loc_id)
		ON UPDATE CASCADE ON DELETE CASCADE,
	count_date DATE NOT NULL UNIQUE,
	base_stock INTEGER NOT NULL DEFAULT 0 CHECK (base_stock >= 0),
	safety_stock INTEGER NOT NULL DEFAULT 0 CHECK (safety_stock >= 0),
	lead_days INTEGER NOT NULL,
	UNIQUE(item_id, loc_id, count_date));




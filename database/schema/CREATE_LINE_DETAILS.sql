CREATE TABLE line_details (
	line_detail_id BIGSERIAL PRIMARY KEY,
	lineitem_id BIGINT NOT NULL REFERENCES ar_lines(lineitem_id),
	inv_lot_id BIGINT NOT NULL REFERENCES inventory_lots(inv_lot_id));

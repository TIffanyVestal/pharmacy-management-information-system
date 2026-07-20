CREATE OR REPLACE VIEW avg_lead_time AS
SELECT
	inventory_lots.vendor_id,
	AVG(inventory_lots.recv_date - inventory_lots.order_date)::NUMERIC(10,2) AS avg_lead_days
FROM inventory_lots
GROUP BY inventory_lots.vendor_id
ORDER BY inventory_lots.vendor_id;


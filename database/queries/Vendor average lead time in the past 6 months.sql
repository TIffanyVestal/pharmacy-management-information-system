SELECT
	vendors.vendor_id,
	vendors.vendor_name,
	ROUND(AVG(inventory_lots.recv_date - inventory_lots.order_date), 2) AS avg_lead_time
FROM inventory_lots
JOIN vendors ON vendors.vendor_id = inventory_lots.vendor_id
WHERE inventory_lots.vendor_id = 46
AND inventory_lots.order_date >= CURRENT_DATE - INTERVAL '6 months'
GROUP BY
	vendors.vendor_id,
	Vendors.vendor_name;

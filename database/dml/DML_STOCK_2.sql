UPDATE stock_tracker
SET base_stock = 15,
	safety_stock = 6
WHERE item_id = 12
AND loc_id = 1
AND count_date = '2026-04-12' :: DATE;
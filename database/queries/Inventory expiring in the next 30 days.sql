SELECT
	items.item_name,
	inventory_lots.lot_num,
	locations.loc_name,
	inventory_lots.exp_date,
	inventory_lots.lot_qty
FROM inventory_lots
JOIN items ON items.item_id = inventory_lots.item_id
JOIN locations ON locations.loc_id = inventory_lots.loc_id
WHERE inventory_lots.exp_date BETWEEN CURRENT_DATE
	AND CURRENT_DATE + INTERVAL '30 days'
ORDER BY inventory_lots.exp_date ASC;

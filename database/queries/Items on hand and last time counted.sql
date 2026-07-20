WITH latest_count AS (
	SELECT
		stock_tracker.item_id,
		stock_tracker.loc_id,
		stock_tracker.count_date,
		stock_tracker.phys_count,
		ROW_NUMBER() OVER (
			PARTITION BY stock_tracker.item_id, stock_tracker.loc_id
			ORDER BY stock_tracker.count_date DESC) AS rn
	FROM stock_tracker)

SELECT
	items.item_name,
	items.item_sku,
	locations.loc_name,
	SUM(inventory_lots.lot_qty) AS qty_on_hand,
	latest_count.phys_count,
	latest_count.count_date AS last_counted
FROM items
JOIN inventory_lots ON inventory_lots.item_id = items.item_id
JOIN locations ON locations.loc_id = inventory_lots.loc_id
LEFT JOIN latest_count
	ON latest_count.item_id = items.item_id
	AND latest_count.loc_id = inventory_lots.loc_id
	AND latest_count.rn = 1
WHERE items.item_sku = 'SKU00001'
GROUP BY
	items.item_name,
	items.item_sku,
	locations.loc_name,
	latest_count.phys_count,
	latest_count.count_date
ORDER BY locations.loc_name;

WITH latest_counts AS (
	SELECT
		stock_tracker.item_id,
		stock_tracker.loc_id,
		stock_tracker.count_date,
		stock_tracker.base_stock,
		stock_tracker.safety_stock,
		stock_tracker.phys_count,
		ROW_NUMBER() OVER (
			PARTITION BY stock_tracker.item_id, stock_tracker.loc_id
			ORDER BY stock_tracker.count_date DESC) AS rn
	FROM stock_tracker)

SELECT
	items.item_name,
	locations.loc_name,
	latest_counts.count_date,
	latest_counts.safety_stock,
	latest_counts.phys_count
FROM latest_counts
JOIN items ON items.item_id = latest_counts.item_id
JOIN locations ON locations.loc_id = latest_counts.loc_id
WHERE latest_counts.rn = 1
AND latest_counts.phys_count <= latest_counts.safety_stock
ORDER BY latest_counts.phys_count ASC;

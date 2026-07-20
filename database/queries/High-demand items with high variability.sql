SELECT
	item_name,
	loc_id,
	avg_qty,
	std_dev_qty
FROM item_usage_stats
WHERE avg_qty >= 2
AND std_dev_qty >= 1
ORDER BY
	std_dev_qty DESC,
	avg_qty DESC;

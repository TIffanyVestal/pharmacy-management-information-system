CREATE OR REPLACE VIEW avg_daily_usage AS
SELECT
	item_sales.loc_id,
	item_sales.item_id,
	(SUM(item_sales.qty_sold) / 30.0 ) :: NUMERIC(10,2) AS daily_avg,
	SUM(item_sales.qty_sold) AS total_sold
FROM item_sales
WHERE item_sales.sale_date >= (CURRENT_DATE - INTERVAL '30 days')
GROUP BY item_sales.loc_id, item_sales.item_id
ORDER BY item_sales.loc_id, item_sales.item_id;

SELECT
	items.item_name,
	SUM(ar_lines.ar_line_price) AS total_income,
	SUM(ar_lines.item_qty) AS total_qty_sold
FROM ar_lines
JOIN items ON items.item_id = ar_lines.item_id
GROUP BY items.item_name
ORDER BY total_income DESC
LIMIT 10;

--seasonal items are on sale at 50% off
UPDATE items
SET item_price = item_price * 0.50
WHERE item_type = 'SEASONAL';
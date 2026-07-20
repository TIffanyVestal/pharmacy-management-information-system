--increase price of all RX items by 10%
UPDATE items
SET item_price = item_price * 1.10
WHERE item_type = 'RX';
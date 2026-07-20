--This I just did because after generating a synthetic dataset for this table, I realized that I had zeros in the lot_qty column, 
--which wouldn't make sense because a lot quantity of zero simply wouldn't exist so I replaced them with a low number.

UPDATE inventory_lots
SET lot_qty = 5
WHERE lot_qty = 0;
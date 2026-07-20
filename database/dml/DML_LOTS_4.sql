UPDATE inventory_lots
SET cost_per_unit = cost_per_unit - 12.00::MONEY
WHERE inv_lot_id = 5;
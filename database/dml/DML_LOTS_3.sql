ALTER TABLE inventory_lots
ADD COLUMN IF NOT EXISTS lot_total MONEY;

UPDATE inventory_lots
SET lot_total = cost_per_unit * lot_qty;
ALTER TABLE inventory_lots
ADD CONSTRAINT lots_constraint_unique
UNIQUE (vendor_id, item_id, loc_id, lot_num);

BEGIN;
CREATE INDEX IF NOT EXISTS pantry_category_price ON pantry_items(category_id, unit_price_cents);
CREATE INDEX IF NOT EXISTS pantry_price ON pantry_items(unit_price_cents);
COMMIT;

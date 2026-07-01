ALTER TABLE menu_items
    ADD COLUMN is_popular BOOLEAN NOT NULL DEFAULT FALSE AFTER available;

CREATE INDEX idx_menu_items_popular ON menu_items(shop_id, is_popular);

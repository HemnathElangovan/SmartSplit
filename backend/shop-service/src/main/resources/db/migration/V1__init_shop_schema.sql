CREATE TABLE shops (
    id CHAR(36) NOT NULL PRIMARY KEY,
    owner_id CHAR(36) NOT NULL,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    address VARCHAR(500),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    merchant_upi VARCHAR(100),
    qr_data TEXT,
    phone VARCHAR(20),
    image_url VARCHAR(500),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE INDEX idx_shops_name ON shops(name);
CREATE INDEX idx_shops_owner ON shops(owner_id);

CREATE TABLE menu_categories (
    id CHAR(36) NOT NULL PRIMARY KEY,
    shop_id CHAR(36) NOT NULL,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(500),
    sort_order INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_menu_categories_shop FOREIGN KEY (shop_id) REFERENCES shops(id) ON DELETE CASCADE
);

CREATE INDEX idx_menu_categories_shop ON menu_categories(shop_id);

CREATE TABLE menu_items (
    id CHAR(36) NOT NULL PRIMARY KEY,
    shop_id CHAR(36) NOT NULL,
    category_id CHAR(36) NOT NULL,
    name VARCHAR(200) NOT NULL,
    description VARCHAR(500),
    price DECIMAL(10, 2) NOT NULL,
    image_url VARCHAR(500),
    available BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_menu_items_shop FOREIGN KEY (shop_id) REFERENCES shops(id) ON DELETE CASCADE,
    CONSTRAINT fk_menu_items_category FOREIGN KEY (category_id) REFERENCES menu_categories(id) ON DELETE CASCADE
);

CREATE INDEX idx_menu_items_shop ON menu_items(shop_id);
CREATE INDEX idx_menu_items_category ON menu_items(category_id);

CREATE TABLE frequently_ordered_items (
    id CHAR(36) NOT NULL PRIMARY KEY,
    shop_id CHAR(36) NOT NULL,
    menu_item_id CHAR(36) NOT NULL,
    order_count INT NOT NULL DEFAULT 0,
    last_ordered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_frequent_order UNIQUE (shop_id, menu_item_id),
    CONSTRAINT fk_frequent_orders_shop FOREIGN KEY (shop_id) REFERENCES shops(id) ON DELETE CASCADE,
    CONSTRAINT fk_frequent_orders_item FOREIGN KEY (menu_item_id) REFERENCES menu_items(id) ON DELETE CASCADE
);

CREATE INDEX idx_frequent_orders_shop ON frequently_ordered_items(shop_id, order_count DESC);

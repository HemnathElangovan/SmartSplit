ALTER TABLE expenses
    ADD COLUMN shop_id CHAR(36) NOT NULL DEFAULT '00000000-0000-0000-0000-000000000000' AFTER group_id,
    ADD COLUMN shop_name VARCHAR(255) AFTER shop_id,
    ADD COLUMN tip DECIMAL(19, 4) DEFAULT 0 AFTER discount,
    ADD COLUMN service_charge DECIMAL(19, 4) DEFAULT 0 AFTER tip;

ALTER TABLE expenses ALTER COLUMN shop_id DROP DEFAULT;

ALTER TABLE expense_items
    ADD COLUMN menu_item_id CHAR(36) AFTER expense_id;

CREATE INDEX idx_expenses_shop ON expenses(shop_id);
CREATE INDEX idx_expense_items_menu_item ON expense_items(menu_item_id);

CREATE TABLE expense_balance_effects (
    id CHAR(36) NOT NULL PRIMARY KEY,
    expense_id CHAR(36) NOT NULL,
    group_id CHAR(36) NOT NULL,
    from_user_id CHAR(36) NOT NULL,
    to_user_id CHAR(36) NOT NULL,
    amount DECIMAL(19, 4) NOT NULL,
    currency VARCHAR(3) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_balance_effects_expense FOREIGN KEY (expense_id) REFERENCES expenses(id) ON DELETE CASCADE
);

CREATE INDEX idx_balance_effects_expense ON expense_balance_effects(expense_id);
CREATE INDEX idx_balance_effects_group ON expense_balance_effects(group_id);

CREATE TABLE group_debts (
    id CHAR(36) NOT NULL PRIMARY KEY,
    group_id CHAR(36) NOT NULL,
    debtor_id CHAR(36) NOT NULL,
    creditor_id CHAR(36) NOT NULL,
    amount DECIMAL(19, 4) NOT NULL DEFAULT 0,
    currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uk_group_debt UNIQUE (group_id, debtor_id, creditor_id)
);

CREATE INDEX idx_group_debts_group ON group_debts(group_id);

CREATE TABLE friend_balances (
    id CHAR(36) NOT NULL PRIMARY KEY,
    user_id CHAR(36) NOT NULL,
    friend_user_id CHAR(36) NOT NULL,
    amount DECIMAL(19, 4) NOT NULL DEFAULT 0,
    currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uk_friend_balance UNIQUE (user_id, friend_user_id)
);

CREATE INDEX idx_friend_balances_user ON friend_balances(user_id);

CREATE TABLE personal_balances (
    user_id CHAR(36) NOT NULL PRIMARY KEY,
    total_owed_to_me DECIMAL(19, 4) NOT NULL DEFAULT 0,
    total_i_owe DECIMAL(19, 4) NOT NULL DEFAULT 0,
    currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

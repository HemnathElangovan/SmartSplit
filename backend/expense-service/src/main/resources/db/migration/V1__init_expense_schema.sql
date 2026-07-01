CREATE TABLE expenses (
    id CHAR(36) NOT NULL PRIMARY KEY,
    group_id CHAR(36) NOT NULL,
    paid_by_user_id CHAR(36) NOT NULL,
    created_by_user_id CHAR(36) NOT NULL,
    title VARCHAR(255) NOT NULL,
    amount DECIMAL(19, 4) NOT NULL,
    currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    category VARCHAR(100),
    notes TEXT,
    tax DECIMAL(19, 4) DEFAULT 0,
    discount DECIMAL(19, 4) DEFAULT 0,
    split_type VARCHAR(20) NOT NULL,
    expense_date DATE NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE INDEX idx_expenses_group ON expenses(group_id);
CREATE INDEX idx_expenses_date ON expenses(expense_date);
CREATE INDEX idx_expenses_category ON expenses(category);
CREATE INDEX idx_expenses_group_date ON expenses(group_id, expense_date);

CREATE TABLE expense_items (
    id CHAR(36) NOT NULL PRIMARY KEY,
    expense_id CHAR(36) NOT NULL,
    name VARCHAR(255) NOT NULL,
    amount DECIMAL(19, 4) NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    CONSTRAINT fk_expense_items_expense FOREIGN KEY (expense_id) REFERENCES expenses(id) ON DELETE CASCADE
);

CREATE INDEX idx_expense_items_expense ON expense_items(expense_id);

CREATE TABLE expense_participants (
    id CHAR(36) NOT NULL PRIMARY KEY,
    expense_id CHAR(36) NOT NULL,
    user_id CHAR(36) NOT NULL,
    share_amount DECIMAL(19, 4) NOT NULL,
    weight INT,
    percentage DECIMAL(5, 2),
    assigned_item_ids TEXT,
    CONSTRAINT fk_expense_participants_expense FOREIGN KEY (expense_id) REFERENCES expenses(id) ON DELETE CASCADE,
    CONSTRAINT uk_expense_participant UNIQUE (expense_id, user_id)
);

CREATE INDEX idx_expense_participants_expense ON expense_participants(expense_id);
CREATE INDEX idx_expense_participants_user ON expense_participants(user_id);

CREATE TABLE expense_attachments (
    id CHAR(36) NOT NULL PRIMARY KEY,
    expense_id CHAR(36) NOT NULL,
    file_url VARCHAR(500) NOT NULL,
    file_type VARCHAR(100),
    file_name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_expense_attachments_expense FOREIGN KEY (expense_id) REFERENCES expenses(id) ON DELETE CASCADE
);

CREATE INDEX idx_expense_attachments_expense ON expense_attachments(expense_id);

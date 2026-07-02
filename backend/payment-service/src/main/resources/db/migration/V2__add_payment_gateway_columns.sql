ALTER TABLE payments
    ADD COLUMN gateway_type VARCHAR(30) NULL,
    ADD COLUMN transaction_reference VARCHAR(255) NULL,
    ADD COLUMN upi_intent_uri VARCHAR(1024) NULL,
    ADD COLUMN payer_vpa VARCHAR(255) NULL,
    ADD COLUMN receiver_vpa VARCHAR(255) NULL;

CREATE INDEX idx_payments_transaction_reference ON payments (transaction_reference);
CREATE INDEX idx_payments_gateway_type ON payments (gateway_type);

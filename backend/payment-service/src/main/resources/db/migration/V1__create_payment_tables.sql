CREATE TABLE payments (
    id                          CHAR(36)        NOT NULL PRIMARY KEY,
    payer_id                    CHAR(36)        NOT NULL,
    receiver_id                 CHAR(36)        NOT NULL,
    amount                      DECIMAL(19, 4)  NOT NULL,
    paid_amount                 DECIMAL(19, 4)  NOT NULL DEFAULT 0,
    currency                    VARCHAR(10)     NOT NULL DEFAULT 'USD',
    status                      VARCHAR(20)     NOT NULL,
    payment_method              VARCHAR(30)     NOT NULL,
    group_id                    CHAR(36)        NULL,
    settlement_id               CHAR(36)        NULL,
    settlement_transaction_id   CHAR(36)        NULL,
    description                 VARCHAR(500)    NULL,
    reference_id                CHAR(36)        NULL,
    reference_type              VARCHAR(50)     NULL,
    created_by                  CHAR(36)        NOT NULL,
    expires_at                  TIMESTAMP(6)    NULL,
    created_at                  TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at                  TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    completed_at                TIMESTAMP(6)    NULL,
    INDEX idx_payments_payer_id (payer_id),
    INDEX idx_payments_receiver_id (receiver_id),
    INDEX idx_payments_status (status),
    INDEX idx_payments_settlement_id (settlement_id),
    INDEX idx_payments_created_by (created_by)
);

CREATE TABLE payment_history (
    id              CHAR(36)        NOT NULL PRIMARY KEY,
    payment_id      CHAR(36)        NOT NULL,
    from_status     VARCHAR(20)     NULL,
    to_status       VARCHAR(20)     NOT NULL,
    changed_by      CHAR(36)        NOT NULL,
    note            VARCHAR(500)    NULL,
    created_at      TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    CONSTRAINT fk_payment_history_payment
        FOREIGN KEY (payment_id) REFERENCES payments (id) ON DELETE CASCADE,
    INDEX idx_payment_history_payment_id (payment_id)
);

CREATE TABLE ledger_entries (
    id              CHAR(36)        NOT NULL PRIMARY KEY,
    event_type      VARCHAR(50)     NOT NULL,
    reference_id    CHAR(36)        NULL,
    reference_type  VARCHAR(50)     NULL,
    group_id        CHAR(36)        NULL,
    user_id         CHAR(36)        NOT NULL,
    counterparty_id CHAR(36)        NULL,
    amount          DECIMAL(19, 4)  NULL,
    currency        VARCHAR(10)     NOT NULL DEFAULT 'USD',
    description     VARCHAR(500)    NULL,
    created_at      TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    INDEX idx_ledger_entries_user_id (user_id),
    INDEX idx_ledger_entries_event_type (event_type),
    INDEX idx_ledger_entries_reference_id (reference_id),
    INDEX idx_ledger_entries_created_at (created_at)
);

CREATE TABLE audit_logs (
    id              CHAR(36)        NOT NULL PRIMARY KEY,
    reference_id    CHAR(36)        NOT NULL,
    reference_type  VARCHAR(50)     NOT NULL,
    before_balance  DECIMAL(19, 4)  NOT NULL,
    after_balance   DECIMAL(19, 4)  NOT NULL,
    performed_by    CHAR(36)        NOT NULL,
    currency        VARCHAR(10)     NOT NULL DEFAULT 'USD',
    created_at      TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    INDEX idx_audit_logs_reference_id (reference_id),
    INDEX idx_audit_logs_performed_by (performed_by)
);

CREATE TABLE payment_receipts (
    id              CHAR(36)        NOT NULL PRIMARY KEY,
    payment_id      CHAR(36)        NOT NULL UNIQUE,
    receipt_number  VARCHAR(50)     NOT NULL UNIQUE,
    payer_id        CHAR(36)        NOT NULL,
    receiver_id     CHAR(36)        NOT NULL,
    amount          DECIMAL(19, 4)  NOT NULL,
    currency        VARCHAR(10)     NOT NULL DEFAULT 'USD',
    payment_method  VARCHAR(30)     NOT NULL,
    settlement_id   CHAR(36)        NULL,
    issued_at       TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    CONSTRAINT fk_payment_receipts_payment
        FOREIGN KEY (payment_id) REFERENCES payments (id) ON DELETE CASCADE,
    INDEX idx_payment_receipts_receipt_number (receipt_number)
);

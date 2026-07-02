CREATE TABLE settlements (
    id              CHAR(36)        NOT NULL PRIMARY KEY,
    group_id        CHAR(36)        NOT NULL,
    created_by      CHAR(36)        NOT NULL,
    status          VARCHAR(30)     NOT NULL,
    total_amount    DECIMAL(19, 4)  NOT NULL DEFAULT 0,
    optimized_amount DECIMAL(19, 4) NOT NULL DEFAULT 0,
    algorithm_used  VARCHAR(30)     NOT NULL,
    created_at      TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at      TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    INDEX idx_settlements_group_id (group_id),
    INDEX idx_settlements_status (status),
    INDEX idx_settlements_created_by (created_by)
);

CREATE TABLE settlement_transactions (
    id              CHAR(36)        NOT NULL PRIMARY KEY,
    settlement_id   CHAR(36)        NOT NULL,
    payer_id        CHAR(36)        NOT NULL,
    receiver_id     CHAR(36)        NOT NULL,
    amount          DECIMAL(19, 4)  NOT NULL,
    status          VARCHAR(30)     NOT NULL,
    payment_method  VARCHAR(30)     NOT NULL,
    upi_reference   VARCHAR(255)    NULL,
    created_at      TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    completed_at    TIMESTAMP(6)    NULL,
    CONSTRAINT fk_settlement_transactions_settlement
        FOREIGN KEY (settlement_id) REFERENCES settlements (id) ON DELETE CASCADE,
    INDEX idx_settlement_transactions_settlement_id (settlement_id),
    INDEX idx_settlement_transactions_payer_id (payer_id),
    INDEX idx_settlement_transactions_receiver_id (receiver_id)
);

CREATE TABLE settlement_history (
    id                          CHAR(36)        NOT NULL PRIMARY KEY,
    group_id                    CHAR(36)        NOT NULL,
    algorithm                   VARCHAR(30)     NOT NULL,
    before_transaction_count    INT             NOT NULL,
    after_transaction_count     INT             NOT NULL,
    money_saved                 DECIMAL(19, 4)  NOT NULL DEFAULT 0,
    created_at                  TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    INDEX idx_settlement_history_group_id (group_id)
);

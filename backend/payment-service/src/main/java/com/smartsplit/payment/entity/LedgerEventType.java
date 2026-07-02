package com.smartsplit.payment.entity;

/**
 * Financial event types recorded in the ledger.
 */
public enum LedgerEventType {
    EXPENSE_CREATED,
    SETTLEMENT_CREATED,
    SETTLEMENT_CONFIRMED,
    PAYMENT_INITIATED,
    PAYMENT_COMPLETED,
    PAYMENT_CANCELLED,
    PAYMENT_FAILED
}

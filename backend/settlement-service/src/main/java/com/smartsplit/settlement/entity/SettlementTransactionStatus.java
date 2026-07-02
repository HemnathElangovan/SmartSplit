package com.smartsplit.settlement.entity;

/**
 * Lifecycle status of an individual settlement transaction.
 */
public enum SettlementTransactionStatus {
    PENDING,
    COMPLETED,
    FAILED,
    CANCELLED
}

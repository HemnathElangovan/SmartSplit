package com.smartsplit.settlement.entity;

/**
 * Lifecycle status of a group settlement.
 */
public enum SettlementStatus {
    PENDING,
    PARTIALLY_COMPLETED,
    COMPLETED,
    FAILED,
    CANCELLED
}

package com.smartsplit.payment.entity;

/**
 * Lifecycle status of a payment.
 */
public enum PaymentStatus {
    PENDING,
    PAID,
    PARTIAL,
    CANCELLED,
    FAILED,
    EXPIRED
}

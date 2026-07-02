package com.smartsplit.payment.gateway;

/**
 * Return status reported by a payment gateway after user interaction.
 */
public enum GatewayReturnStatus {
    PENDING,
    SUCCESS,
    CANCELLED,
    FAILED
}

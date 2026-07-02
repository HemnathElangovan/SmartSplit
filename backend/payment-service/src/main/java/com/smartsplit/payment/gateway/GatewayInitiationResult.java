package com.smartsplit.payment.gateway;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Result of a gateway payment initiation.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class GatewayInitiationResult {

    private PaymentGatewayType gatewayType;
    private GatewayReturnStatus status;
    private String transactionReference;
    private String upiIntentUri;
    private String message;
}

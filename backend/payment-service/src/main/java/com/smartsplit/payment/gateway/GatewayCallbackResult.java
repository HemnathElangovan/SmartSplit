package com.smartsplit.payment.gateway;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Normalized result of processing a gateway callback.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class GatewayCallbackResult {

    private GatewayReturnStatus returnStatus;
    private String transactionReference;
    private String message;
    private boolean terminal;
}

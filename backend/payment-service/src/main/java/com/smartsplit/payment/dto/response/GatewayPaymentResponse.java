package com.smartsplit.payment.dto.response;

import com.smartsplit.payment.gateway.GatewayReturnStatus;
import com.smartsplit.payment.gateway.PaymentGatewayType;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Response returned after initiating a gateway payment.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class GatewayPaymentResponse {

    private PaymentResponse payment;
    private PaymentGatewayType gatewayType;
    private GatewayReturnStatus returnStatus;
    private String transactionReference;
    private String upiIntentUri;
    private String message;
}

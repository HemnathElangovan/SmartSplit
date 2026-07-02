package com.smartsplit.payment.gateway;

import com.smartsplit.payment.entity.Payment;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Context passed to a gateway when initiating a payment.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class GatewayInitiationContext {

    private Payment payment;
    private String payerVpa;
    private String receiverVpa;
    private String payeeName;
    private String transactionReference;
}

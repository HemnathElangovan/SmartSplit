package com.smartsplit.payment.dto.request;

import com.smartsplit.payment.gateway.PaymentGatewayType;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Request payload for initiating a payment through a gateway.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class GatewayInitiateRequest {

    @NotNull
    private PaymentGatewayType gatewayType;

    @NotBlank
    private String receiverVpa;

    private String payerVpa;
    private String payeeName;
}

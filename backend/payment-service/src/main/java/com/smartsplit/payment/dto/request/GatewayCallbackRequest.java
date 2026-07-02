package com.smartsplit.payment.dto.request;

import com.smartsplit.payment.gateway.GatewayReturnStatus;
import com.smartsplit.payment.gateway.PaymentGatewayType;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * Request payload for handling a gateway return/callback status.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class GatewayCallbackRequest {

    @NotNull
    private PaymentGatewayType gatewayType;

    @NotNull
    private GatewayReturnStatus returnStatus;

    private String transactionReference;
    private String gatewayReference;
    private BigDecimal afterBalance;
    private String note;
}

package com.smartsplit.payment.gateway;

import com.smartsplit.payment.entity.Payment;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * Context passed to a gateway when handling a client return/callback.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class GatewayCallbackContext {

    private Payment payment;
    private GatewayReturnStatus returnStatus;
    private String transactionReference;
    private String gatewayReference;
    private BigDecimal afterBalance;
    private String note;
}

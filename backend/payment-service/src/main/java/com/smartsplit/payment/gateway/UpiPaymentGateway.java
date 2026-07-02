package com.smartsplit.payment.gateway;

import com.smartsplit.payment.gateway.util.UpiIntentUriBuilder;
import com.smartsplit.payment.util.PaymentUtils;
import org.springframework.stereotype.Component;

import java.util.UUID;

/**
 * UPI payment gateway using NPCI intent URI deep links.
 */
@Component
public class UpiPaymentGateway implements PaymentGateway {

    @Override
    public PaymentGatewayType getType() {
        return PaymentGatewayType.UPI;
    }

    @Override
    public GatewayInitiationResult initiate(GatewayInitiationContext context) {
        String transactionReference = context.getTransactionReference() != null
                ? context.getTransactionReference()
                : generateTransactionReference(context.getPayment().getId());

        String intentUri = UpiIntentUriBuilder.build(
                context.getReceiverVpa(),
                context.getPayeeName(),
                PaymentUtils.scale(context.getPayment().getAmount()),
                context.getPayment().getCurrency(),
                context.getPayment().getDescription(),
                transactionReference);

        return GatewayInitiationResult.builder()
                .gatewayType(PaymentGatewayType.UPI)
                .status(GatewayReturnStatus.PENDING)
                .transactionReference(transactionReference)
                .upiIntentUri(intentUri)
                .message("UPI payment initiated")
                .build();
    }

    @Override
    public GatewayCallbackResult handleCallback(GatewayCallbackContext context) {
        GatewayReturnStatus status = context.getReturnStatus() != null
                ? context.getReturnStatus()
                : GatewayReturnStatus.PENDING;

        return GatewayCallbackResult.builder()
                .returnStatus(status)
                .transactionReference(context.getTransactionReference())
                .message("UPI callback processed: " + status)
                .terminal(status != GatewayReturnStatus.PENDING)
                .build();
    }

    private String generateTransactionReference(String paymentId) {
        return "UPI-" + paymentId.substring(0, 8) + "-" + UUID.randomUUID().toString().substring(0, 8);
    }
}

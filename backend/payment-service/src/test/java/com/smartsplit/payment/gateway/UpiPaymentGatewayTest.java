package com.smartsplit.payment.gateway;

import com.smartsplit.payment.entity.Payment;
import com.smartsplit.payment.entity.PaymentMethod;
import com.smartsplit.payment.entity.PaymentStatus;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * Unit tests for {@link UpiPaymentGateway}.
 */
class UpiPaymentGatewayTest {

    private final UpiPaymentGateway gateway = new UpiPaymentGateway();

    @Test
    void initiateReturnsPendingWithIntentUri() {
        Payment payment = samplePayment();

        GatewayInitiationResult result = gateway.initiate(GatewayInitiationContext.builder()
                .payment(payment)
                .receiverVpa("payee@upi")
                .payeeName("Payee")
                .build());

        assertThat(result.getGatewayType()).isEqualTo(PaymentGatewayType.UPI);
        assertThat(result.getStatus()).isEqualTo(GatewayReturnStatus.PENDING);
        assertThat(result.getUpiIntentUri()).startsWith("upi://pay?");
        assertThat(result.getTransactionReference()).startsWith("UPI-");
    }

    @Test
    void handleCallbackReturnsTerminalForSuccess() {
        GatewayCallbackResult result = gateway.handleCallback(GatewayCallbackContext.builder()
                .payment(samplePayment())
                .returnStatus(GatewayReturnStatus.SUCCESS)
                .transactionReference("UPI-REF-1")
                .build());

        assertThat(result.getReturnStatus()).isEqualTo(GatewayReturnStatus.SUCCESS);
        assertThat(result.isTerminal()).isTrue();
    }

    @Test
    void handleCallbackReturnsNonTerminalForPending() {
        GatewayCallbackResult result = gateway.handleCallback(GatewayCallbackContext.builder()
                .payment(samplePayment())
                .returnStatus(GatewayReturnStatus.PENDING)
                .build());

        assertThat(result.isTerminal()).isFalse();
    }

    private Payment samplePayment() {
        return Payment.builder()
                .id("payment-12345678-abcd")
                .payerId("user-1")
                .receiverId("user-2")
                .amount(new BigDecimal("100.00"))
                .paidAmount(BigDecimal.ZERO)
                .currency("INR")
                .status(PaymentStatus.PENDING)
                .paymentMethod(PaymentMethod.MANUAL)
                .createdBy("user-1")
                .description("Test payment")
                .build();
    }
}

package com.smartsplit.payment.gateway;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThatThrownBy;

/**
 * Unit tests for placeholder payment gateways.
 */
class PlaceholderGatewayTest {

    @Test
    void razorpayGatewayThrowsUnsupported() {
        RazorpayGateway gateway = new RazorpayGateway();
        assertThatThrownBy(() -> gateway.initiate(GatewayInitiationContext.builder().build()))
                .isInstanceOf(UnsupportedOperationException.class)
                .hasMessageContaining("Razorpay");
    }

    @Test
    void stripeGatewayThrowsUnsupported() {
        StripeGateway gateway = new StripeGateway();
        assertThatThrownBy(() -> gateway.initiate(GatewayInitiationContext.builder().build()))
                .isInstanceOf(UnsupportedOperationException.class)
                .hasMessageContaining("Stripe");
    }

    @Test
    void cashGatewayThrowsUnsupported() {
        CashGateway gateway = new CashGateway();
        assertThatThrownBy(() -> gateway.initiate(GatewayInitiationContext.builder().build()))
                .isInstanceOf(UnsupportedOperationException.class)
                .hasMessageContaining("Cash");
    }
}

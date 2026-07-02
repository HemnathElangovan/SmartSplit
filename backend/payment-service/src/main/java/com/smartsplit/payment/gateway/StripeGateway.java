package com.smartsplit.payment.gateway;

import org.springframework.stereotype.Component;

/**
 * Placeholder for Stripe payment gateway integration.
 */
@Component
public class StripeGateway implements PaymentGateway {

    @Override
    public PaymentGatewayType getType() {
        return PaymentGatewayType.STRIPE;
    }

    @Override
    public GatewayInitiationResult initiate(GatewayInitiationContext context) {
        throw new UnsupportedOperationException("Stripe gateway is not implemented yet");
    }

    @Override
    public GatewayCallbackResult handleCallback(GatewayCallbackContext context) {
        throw new UnsupportedOperationException("Stripe gateway is not implemented yet");
    }
}

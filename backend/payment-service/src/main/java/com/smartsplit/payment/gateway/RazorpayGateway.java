package com.smartsplit.payment.gateway;

import org.springframework.stereotype.Component;

/**
 * Placeholder for Razorpay payment gateway integration.
 */
@Component
public class RazorpayGateway implements PaymentGateway {

    @Override
    public PaymentGatewayType getType() {
        return PaymentGatewayType.RAZORPAY;
    }

    @Override
    public GatewayInitiationResult initiate(GatewayInitiationContext context) {
        throw new UnsupportedOperationException("Razorpay gateway is not implemented yet");
    }

    @Override
    public GatewayCallbackResult handleCallback(GatewayCallbackContext context) {
        throw new UnsupportedOperationException("Razorpay gateway is not implemented yet");
    }
}

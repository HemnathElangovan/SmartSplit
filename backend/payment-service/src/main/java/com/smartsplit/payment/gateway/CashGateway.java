package com.smartsplit.payment.gateway;

import org.springframework.stereotype.Component;

/**
 * Placeholder for cash payment gateway integration.
 */
@Component
public class CashGateway implements PaymentGateway {

    @Override
    public PaymentGatewayType getType() {
        return PaymentGatewayType.CASH;
    }

    @Override
    public GatewayInitiationResult initiate(GatewayInitiationContext context) {
        throw new UnsupportedOperationException("Cash gateway is not implemented yet");
    }

    @Override
    public GatewayCallbackResult handleCallback(GatewayCallbackContext context) {
        throw new UnsupportedOperationException("Cash gateway is not implemented yet");
    }
}

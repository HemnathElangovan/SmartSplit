package com.smartsplit.payment.gateway;

import com.smartsplit.payment.entity.Payment;

/**
 * Contract for payment gateway strategy implementations.
 */
public interface PaymentGateway {

    /**
     * Returns the gateway type handled by this implementation.
     *
     * @return gateway type
     */
    PaymentGatewayType getType();

    /**
     * Initiates a payment through the gateway.
     *
     * @param request initiation context
     * @return initiation result including intent URI or redirect data
     */
    GatewayInitiationResult initiate(GatewayInitiationContext request);

    /**
     * Processes a callback/return status from the gateway client.
     *
     * @param context callback context
     * @return normalized callback result
     */
    GatewayCallbackResult handleCallback(GatewayCallbackContext context);
}

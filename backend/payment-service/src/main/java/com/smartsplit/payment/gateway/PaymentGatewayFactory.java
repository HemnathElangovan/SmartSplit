package com.smartsplit.payment.gateway;

import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.common.exception.ErrorCode;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

/**
 * Resolves the appropriate payment gateway strategy implementation.
 */
@Component
@RequiredArgsConstructor
public class PaymentGatewayFactory {

    private final UpiPaymentGateway upiPaymentGateway;
    private final RazorpayGateway razorpayGateway;
    private final StripeGateway stripeGateway;
    private final CashGateway cashGateway;

    /**
     * Returns the gateway implementation for the requested type.
     *
     * @param type gateway type
     * @return matching gateway strategy
     */
    public PaymentGateway getGateway(PaymentGatewayType type) {
        return switch (type) {
            case UPI -> upiPaymentGateway;
            case RAZORPAY -> razorpayGateway;
            case STRIPE -> stripeGateway;
            case CASH -> cashGateway;
        };
    }

    /**
     * Returns the gateway or throws when the implementation is unavailable.
     *
     * @param type gateway type
     * @return matching gateway strategy
     */
    public PaymentGateway requireGateway(PaymentGatewayType type) {
        try {
            return getGateway(type);
        } catch (UnsupportedOperationException ex) {
            throw new BusinessException(ErrorCode.PAYMENT_GATEWAY_UNSUPPORTED);
        }
    }
}

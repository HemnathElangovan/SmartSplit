package com.smartsplit.payment.exception;

import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.common.exception.ErrorCode;

/**
 * Payment-specific business exception wrapper.
 */
public class PaymentException extends BusinessException {

    /**
     * Creates a payment exception for the given error code.
     *
     * @param errorCode platform error code
     */
    public PaymentException(ErrorCode errorCode) {
        super(errorCode);
    }
}

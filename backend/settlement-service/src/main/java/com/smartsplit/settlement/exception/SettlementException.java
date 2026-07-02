package com.smartsplit.settlement.exception;

import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.common.exception.ErrorCode;

/**
 * Settlement-specific business exception wrapper.
 */
public class SettlementException extends BusinessException {

    /**
     * Creates a settlement exception for the given error code.
     *
     * @param errorCode platform error code
     */
    public SettlementException(ErrorCode errorCode) {
        super(errorCode);
    }
}

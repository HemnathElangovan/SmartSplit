package com.smartsplit.payment.dto.request;

import jakarta.validation.constraints.Positive;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * Request payload for completing a payment.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CompletePaymentRequest {

    @Positive
    private BigDecimal amount;

    private BigDecimal afterBalance;
    private String note;
}

package com.smartsplit.payment.dto.request;

import com.smartsplit.payment.entity.PaymentMethod;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.Instant;

/**
 * Request payload for initiating a new payment.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CreatePaymentRequest {

    @NotBlank
    private String receiverId;

    @NotNull
    @Positive
    private BigDecimal amount;

    private String currency;

    @NotNull
    private PaymentMethod paymentMethod;

    private String groupId;
    private String settlementId;
    private String settlementTransactionId;
    private String description;
    private String referenceId;
    private String referenceType;
    private BigDecimal beforeBalance;
    private Instant expiresAt;
}

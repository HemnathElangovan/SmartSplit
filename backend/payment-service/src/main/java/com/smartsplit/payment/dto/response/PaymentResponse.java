package com.smartsplit.payment.dto.response;

import com.smartsplit.payment.entity.PaymentMethod;
import com.smartsplit.payment.entity.PaymentStatus;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.Instant;

/**
 * Summary response for a payment.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PaymentResponse {

    private String id;
    private String payerId;
    private String receiverId;
    private BigDecimal amount;
    private BigDecimal paidAmount;
    private BigDecimal remainingAmount;
    private String currency;
    private PaymentStatus status;
    private PaymentMethod paymentMethod;
    private String groupId;
    private String settlementId;
    private String settlementTransactionId;
    private String description;
    private String referenceId;
    private String referenceType;
    private String createdBy;
    private Instant expiresAt;
    private Instant createdAt;
    private Instant updatedAt;
    private Instant completedAt;
    private String gatewayType;
    private String transactionReference;
    private String upiIntentUri;
    private String payerVpa;
    private String receiverVpa;
}

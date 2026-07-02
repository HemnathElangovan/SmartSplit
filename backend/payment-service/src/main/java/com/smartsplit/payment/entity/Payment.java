package com.smartsplit.payment.entity;

import com.smartsplit.payment.gateway.PaymentGatewayType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.PreUpdate;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

/**
 * Represents a financial payment between two users.
 */
@Entity
@Table(name = "payments")
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Payment {

    @Id
    @Column(length = 36, columnDefinition = "CHAR(36)")
    private String id;

    @Column(name = "payer_id", nullable = false, length = 36, columnDefinition = "CHAR(36)")
    private String payerId;

    @Column(name = "receiver_id", nullable = false, length = 36, columnDefinition = "CHAR(36)")
    private String receiverId;

    @Column(nullable = false, precision = 19, scale = 4)
    private BigDecimal amount;

    @Column(name = "paid_amount", nullable = false, precision = 19, scale = 4)
    private BigDecimal paidAmount;

    @Column(nullable = false, length = 10)
    private String currency;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private PaymentStatus status;

    @Enumerated(EnumType.STRING)
    @Column(name = "payment_method", nullable = false, length = 30)
    private PaymentMethod paymentMethod;

    @Column(name = "group_id", length = 36, columnDefinition = "CHAR(36)")
    private String groupId;

    @Column(name = "settlement_id", length = 36, columnDefinition = "CHAR(36)")
    private String settlementId;

    @Column(name = "settlement_transaction_id", length = 36, columnDefinition = "CHAR(36)")
    private String settlementTransactionId;

    @Column(length = 500)
    private String description;

    @Column(name = "reference_id", length = 36, columnDefinition = "CHAR(36)")
    private String referenceId;

    @Column(name = "reference_type", length = 50)
    private String referenceType;

    @Column(name = "created_by", nullable = false, length = 36, columnDefinition = "CHAR(36)")
    private String createdBy;

    @Column(name = "expires_at")
    private Instant expiresAt;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    @Column(name = "completed_at")
    private Instant completedAt;

    @Enumerated(EnumType.STRING)
    @Column(name = "gateway_type", length = 30)
    private PaymentGatewayType gatewayType;

    @Column(name = "transaction_reference", length = 255)
    private String transactionReference;

    @Column(name = "upi_intent_uri", length = 1024)
    private String upiIntentUri;

    @Column(name = "payer_vpa", length = 255)
    private String payerVpa;

    @Column(name = "receiver_vpa", length = 255)
    private String receiverVpa;

    @PrePersist
    void onCreate() {
        if (id == null) {
            id = UUID.randomUUID().toString();
        }
        Instant now = Instant.now();
        createdAt = now;
        updatedAt = now;
        if (status == null) {
            status = PaymentStatus.PENDING;
        }
        if (paidAmount == null) {
            paidAmount = BigDecimal.ZERO;
        }
        if (currency == null) {
            currency = "USD";
        }
    }

    @PreUpdate
    void onUpdate() {
        updatedAt = Instant.now();
    }
}

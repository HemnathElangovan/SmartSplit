package com.smartsplit.settlement.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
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
 * Historical record of a completed settlement optimization for a group.
 */
@Entity
@Table(name = "settlement_history")
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SettlementHistory {

    @Id
    @Column(length = 36, columnDefinition = "CHAR(36)")
    private String id;

    @Column(name = "group_id", nullable = false, length = 36, columnDefinition = "CHAR(36)")
    private String groupId;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    private SettlementAlgorithm algorithm;

    @Column(name = "before_transaction_count", nullable = false)
    private int beforeTransactionCount;

    @Column(name = "after_transaction_count", nullable = false)
    private int afterTransactionCount;

    @Column(name = "money_saved", nullable = false, precision = 19, scale = 4)
    private BigDecimal moneySaved;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    @PrePersist
    void onCreate() {
        if (id == null) {
            id = UUID.randomUUID().toString();
        }
        createdAt = Instant.now();
        if (moneySaved == null) {
            moneySaved = BigDecimal.ZERO;
        }
    }
}

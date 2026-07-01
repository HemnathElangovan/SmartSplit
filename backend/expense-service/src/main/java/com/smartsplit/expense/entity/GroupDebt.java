package com.smartsplit.expense.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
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

@Entity
@Table(name = "group_debts")
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class GroupDebt {

    @Id
    @Column(length = 36, columnDefinition = "CHAR(36)")
    private String id;

    @Column(name = "group_id", nullable = false, length = 36, columnDefinition = "CHAR(36)")
    private String groupId;

    @Column(name = "debtor_id", nullable = false, length = 36, columnDefinition = "CHAR(36)")
    private String debtorId;

    @Column(name = "creditor_id", nullable = false, length = 36, columnDefinition = "CHAR(36)")
    private String creditorId;

    @Column(nullable = false, precision = 19, scale = 4)
    private BigDecimal amount;

    @Column(nullable = false, length = 3)
    private String currency;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    @PrePersist
    void onCreate() {
        if (id == null) {
            id = UUID.randomUUID().toString();
        }
        updatedAt = Instant.now();
        if (currency == null) {
            currency = "USD";
        }
        if (amount == null) {
            amount = BigDecimal.ZERO;
        }
    }

    @PreUpdate
    void onUpdate() {
        updatedAt = Instant.now();
    }
}

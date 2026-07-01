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

@Entity
@Table(name = "personal_balances")
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PersonalBalance {

    @Id
    @Column(name = "user_id", length = 36, columnDefinition = "CHAR(36)")
    private String userId;

    @Column(name = "total_owed_to_me", nullable = false, precision = 19, scale = 4)
    private BigDecimal totalOwedToMe;

    @Column(name = "total_i_owe", nullable = false, precision = 19, scale = 4)
    private BigDecimal totalIOwe;

    @Column(nullable = false, length = 3)
    private String currency;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    @PrePersist
    void onCreate() {
        updatedAt = Instant.now();
        if (currency == null) {
            currency = "USD";
        }
        if (totalOwedToMe == null) {
            totalOwedToMe = BigDecimal.ZERO;
        }
        if (totalIOwe == null) {
            totalIOwe = BigDecimal.ZERO;
        }
    }

    @PreUpdate
    void onUpdate() {
        updatedAt = Instant.now();
    }

    public BigDecimal getNetBalance() {
        return totalOwedToMe.subtract(totalIOwe);
    }
}

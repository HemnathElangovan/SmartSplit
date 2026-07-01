package com.smartsplit.expense.entity;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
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
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Entity
@Table(name = "expenses")
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Expense {

    @Id
    @Column(length = 36, columnDefinition = "CHAR(36)")
    private String id;

    @Column(name = "group_id", nullable = false, length = 36, columnDefinition = "CHAR(36)")
    private String groupId;

    @Column(name = "shop_id", nullable = false, length = 36, columnDefinition = "CHAR(36)")
    private String shopId;

    @Column(name = "shop_name", length = 255)
    private String shopName;

    @Column(name = "paid_by_user_id", nullable = false, length = 36, columnDefinition = "CHAR(36)")
    private String paidByUserId;

    @Column(name = "created_by_user_id", nullable = false, length = 36, columnDefinition = "CHAR(36)")
    private String createdByUserId;

    @Column(nullable = false, length = 255)
    private String title;

    @Column(nullable = false, precision = 19, scale = 4)
    private BigDecimal amount;

    @Column(nullable = false, length = 3)
    private String currency;

    @Column(length = 100)
    private String category;

    @Column(columnDefinition = "TEXT")
    private String notes;

    @Column(precision = 19, scale = 4)
    private BigDecimal tax;

    @Column(precision = 19, scale = 4)
    private BigDecimal discount;

    @Column(precision = 19, scale = 4)
    private BigDecimal tip;

    @Column(name = "service_charge", precision = 19, scale = 4)
    private BigDecimal serviceCharge;

    @Enumerated(EnumType.STRING)
    @Column(name = "split_type", nullable = false, length = 20)
    private SplitType splitType;

    @Column(name = "expense_date", nullable = false)
    private LocalDate expenseDate;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    @OneToMany(mappedBy = "expense", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<ExpenseItem> items = new ArrayList<>();

    @OneToMany(mappedBy = "expense", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<ExpenseParticipant> participants = new ArrayList<>();

    @OneToMany(mappedBy = "expense", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<ExpenseAttachment> attachments = new ArrayList<>();

    @PrePersist
    void onCreate() {
        if (id == null) {
            id = UUID.randomUUID().toString();
        }
        Instant now = Instant.now();
        createdAt = now;
        updatedAt = now;
        if (currency == null) {
            currency = "USD";
        }
        if (tax == null) {
            tax = BigDecimal.ZERO;
        }
        if (discount == null) {
            discount = BigDecimal.ZERO;
        }
        if (tip == null) {
            tip = BigDecimal.ZERO;
        }
        if (serviceCharge == null) {
            serviceCharge = BigDecimal.ZERO;
        }
    }

    @PreUpdate
    void onUpdate() {
        updatedAt = Instant.now();
    }

    public BigDecimal getSubtotal() {
        if (items != null && !items.isEmpty()) {
            return items.stream()
                    .map(ExpenseItem::getLineTotal)
                    .reduce(BigDecimal.ZERO, BigDecimal::add);
        }
        return amount != null ? amount : BigDecimal.ZERO;
    }

    public BigDecimal getNetAmount() {
        return getSubtotal()
                .add(nullToZero(tax))
                .add(nullToZero(serviceCharge))
                .add(nullToZero(tip))
                .subtract(nullToZero(discount));
    }

    public BigDecimal getGrandTotal() {
        return getNetAmount();
    }

    private BigDecimal nullToZero(BigDecimal value) {
        return value != null ? value : BigDecimal.ZERO;
    }
}

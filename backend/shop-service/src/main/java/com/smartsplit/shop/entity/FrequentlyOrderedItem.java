package com.smartsplit.shop.entity;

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

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "frequently_ordered_items")
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class FrequentlyOrderedItem {

    @Id
    @Column(length = 36, columnDefinition = "CHAR(36)")
    private String id;

    @Column(name = "shop_id", nullable = false, length = 36, columnDefinition = "CHAR(36)")
    private String shopId;

    @Column(name = "menu_item_id", nullable = false, length = 36, columnDefinition = "CHAR(36)")
    private String menuItemId;

    @Column(name = "order_count", nullable = false)
    private int orderCount;

    @Column(name = "last_ordered_at", nullable = false)
    private Instant lastOrderedAt;

    @PrePersist
    void onCreate() {
        if (id == null) {
            id = UUID.randomUUID().toString();
        }
        if (lastOrderedAt == null) {
            lastOrderedAt = Instant.now();
        }
    }

    @PreUpdate
    void onUpdate() {
        lastOrderedAt = Instant.now();
    }
}

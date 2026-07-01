package com.smartsplit.shop.dto.response;

import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.Instant;

@Getter
@Setter
@Builder
public class MenuItemResponse {

    private String id;
    private String shopId;
    private String categoryId;
    private String name;
    private String description;
    private BigDecimal price;
    private String imageUrl;
    private boolean available;
    private boolean popular;
    private Instant createdAt;
    private Instant updatedAt;
}

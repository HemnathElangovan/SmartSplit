package com.smartsplit.shop.dto.response;

import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.Instant;

@Getter
@Setter
@Builder
public class ShopResponse {

    private String id;
    private String ownerId;
    private String name;
    private String description;
    private String address;
    private BigDecimal latitude;
    private BigDecimal longitude;
    private String merchantUpi;
    private String qrData;
    private String phone;
    private String imageUrl;
    private Instant createdAt;
    private Instant updatedAt;
}

package com.smartsplit.shop.dto.response;

import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

import java.time.Instant;
import java.util.List;

@Getter
@Setter
@Builder
public class MenuCategoryResponse {

    private String id;
    private String shopId;
    private String name;
    private String description;
    private int sortOrder;
    private Instant createdAt;
    private List<MenuItemResponse> items;
}

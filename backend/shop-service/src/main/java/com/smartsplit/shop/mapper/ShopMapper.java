package com.smartsplit.shop.mapper;

import com.smartsplit.shop.dto.response.MenuCategoryResponse;
import com.smartsplit.shop.dto.response.MenuItemResponse;
import com.smartsplit.shop.dto.response.ShopDetailResponse;
import com.smartsplit.shop.dto.response.ShopResponse;
import com.smartsplit.shop.entity.MenuCategory;
import com.smartsplit.shop.entity.MenuItem;
import com.smartsplit.shop.entity.Shop;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface ShopMapper {

    ShopResponse toShopResponse(Shop shop);

    @Mapping(target = "categories", ignore = true)
    ShopDetailResponse toShopDetailResponse(Shop shop);

    @Mapping(target = "items", ignore = true)
    MenuCategoryResponse toCategoryResponse(MenuCategory category);

    MenuItemResponse toMenuItemResponse(MenuItem menuItem);
}

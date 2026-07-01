package com.smartsplit.shop.service;

import com.smartsplit.common.dto.PageResponse;
import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.common.exception.ErrorCode;
import com.smartsplit.common.security.SecurityUtils;
import com.smartsplit.shop.dto.request.CreateMenuCategoryRequest;
import com.smartsplit.shop.dto.request.CreateMenuItemRequest;
import com.smartsplit.shop.dto.request.CreateShopRequest;
import com.smartsplit.shop.dto.request.UpdateMenuCategoryRequest;
import com.smartsplit.shop.dto.request.UpdateMenuItemRequest;
import com.smartsplit.shop.dto.request.UpdateShopRequest;
import com.smartsplit.shop.dto.response.FrequentlyOrderedItemResponse;
import com.smartsplit.shop.dto.response.MenuCategoryResponse;
import com.smartsplit.shop.dto.response.MenuItemResponse;
import com.smartsplit.shop.dto.response.ShopDetailResponse;
import com.smartsplit.shop.dto.response.ShopResponse;
import com.smartsplit.shop.entity.FrequentlyOrderedItem;
import com.smartsplit.shop.entity.MenuCategory;
import com.smartsplit.shop.entity.MenuItem;
import com.smartsplit.shop.entity.Shop;
import com.smartsplit.shop.mapper.ShopMapper;
import com.smartsplit.shop.repository.FrequentlyOrderedItemRepository;
import com.smartsplit.shop.repository.MenuCategoryRepository;
import com.smartsplit.shop.repository.MenuItemRepository;
import com.smartsplit.shop.repository.ShopRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ShopService {

    private final ShopRepository shopRepository;
    private final MenuCategoryRepository menuCategoryRepository;
    private final MenuItemRepository menuItemRepository;
    private final FrequentlyOrderedItemRepository frequentlyOrderedItemRepository;
    private final ShopMapper shopMapper;

    @Transactional
    public ShopResponse createShop(CreateShopRequest request) {
        String ownerId = SecurityUtils.getCurrentUserId();
        Shop shop = Shop.builder()
                .ownerId(ownerId)
                .name(request.getName())
                .description(request.getDescription())
                .address(request.getAddress())
                .latitude(request.getLatitude())
                .longitude(request.getLongitude())
                .merchantUpi(request.getMerchantUpi())
                .qrData(request.getQrData())
                .phone(request.getPhone())
                .imageUrl(request.getImageUrl())
                .build();
        return shopMapper.toShopResponse(shopRepository.save(shop));
    }

    @Transactional(readOnly = true)
    public PageResponse<ShopResponse> listShops(String name, Pageable pageable) {
        Page<Shop> page = (name == null || name.isBlank())
                ? shopRepository.findAll(pageable)
                : shopRepository.findByNameContainingIgnoreCase(name, pageable);
        return PageResponse.from(page.map(shopMapper::toShopResponse));
    }

    @Transactional(readOnly = true)
    public PageResponse<ShopResponse> searchShops(String query, Pageable pageable) {
        Page<Shop> page = shopRepository.findByNameContainingIgnoreCaseOrAddressContainingIgnoreCase(
                query, query, pageable);
        return PageResponse.from(page.map(shopMapper::toShopResponse));
    }

    @Transactional(readOnly = true)
    public ShopDetailResponse getShopDetail(String shopId) {
        Shop shop = findShopOrThrow(shopId);
        List<MenuCategory> categories = menuCategoryRepository.findByShopIdOrderBySortOrderAsc(shopId);
        List<MenuItem> items = menuItemRepository.findByShopId(shopId);

        Map<String, List<MenuItemResponse>> itemsByCategory = items.stream()
                .map(shopMapper::toMenuItemResponse)
                .collect(Collectors.groupingBy(MenuItemResponse::getCategoryId));

        List<MenuCategoryResponse> categoryResponses = categories.stream()
                .map(category -> {
                    MenuCategoryResponse response = shopMapper.toCategoryResponse(category);
                    response.setItems(itemsByCategory.getOrDefault(category.getId(), List.of()));
                    return response;
                })
                .toList();

        ShopDetailResponse detail = shopMapper.toShopDetailResponse(shop);
        detail.setCategories(categoryResponses);
        return detail;
    }

    @Transactional
    public ShopResponse updateShop(String shopId, UpdateShopRequest request) {
        Shop shop = findOwnedShopOrThrow(shopId);
        shop.setName(request.getName());
        shop.setDescription(request.getDescription());
        shop.setAddress(request.getAddress());
        shop.setLatitude(request.getLatitude());
        shop.setLongitude(request.getLongitude());
        shop.setMerchantUpi(request.getMerchantUpi());
        shop.setQrData(request.getQrData());
        shop.setPhone(request.getPhone());
        shop.setImageUrl(request.getImageUrl());
        return shopMapper.toShopResponse(shopRepository.save(shop));
    }

    @Transactional
    public void deleteShop(String shopId) {
        Shop shop = findOwnedShopOrThrow(shopId);
        shopRepository.delete(shop);
    }

    @Transactional
    public MenuCategoryResponse addMenuCategory(String shopId, CreateMenuCategoryRequest request) {
        findOwnedShopOrThrow(shopId);
        MenuCategory category = MenuCategory.builder()
                .shopId(shopId)
                .name(request.getName())
                .description(request.getDescription())
                .sortOrder(request.getSortOrder())
                .build();
        MenuCategoryResponse response = shopMapper.toCategoryResponse(menuCategoryRepository.save(category));
        response.setItems(List.of());
        return response;
    }

    @Transactional
    public MenuItemResponse addMenuItem(String shopId, CreateMenuItemRequest request) {
        findOwnedShopOrThrow(shopId);
        menuCategoryRepository.findByIdAndShopId(request.getCategoryId(), shopId)
                .orElseThrow(() -> new BusinessException(ErrorCode.NOT_FOUND, "Menu category not found"));

        MenuItem menuItem = MenuItem.builder()
                .shopId(shopId)
                .categoryId(request.getCategoryId())
                .name(request.getName())
                .description(request.getDescription())
                .price(request.getPrice())
                .imageUrl(request.getImageUrl())
                .available(request.isAvailable())
                .popular(request.isPopular())
                .build();
        return shopMapper.toMenuItemResponse(menuItemRepository.save(menuItem));
    }

    @Transactional
    public MenuItemResponse updateMenuItem(String itemId, UpdateMenuItemRequest request) {
        MenuItem menuItem = menuItemRepository.findById(itemId)
                .orElseThrow(() -> new BusinessException(ErrorCode.MENU_ITEM_NOT_FOUND));
        findOwnedShopOrThrow(menuItem.getShopId());

        if (request.getCategoryId() != null && !request.getCategoryId().isBlank()) {
            menuCategoryRepository.findByIdAndShopId(request.getCategoryId(), menuItem.getShopId())
                    .orElseThrow(() -> new BusinessException(ErrorCode.NOT_FOUND, "Menu category not found"));
            menuItem.setCategoryId(request.getCategoryId());
        }

        menuItem.setName(request.getName());
        menuItem.setDescription(request.getDescription());
        menuItem.setPrice(request.getPrice());
        menuItem.setImageUrl(request.getImageUrl());
        menuItem.setAvailable(request.isAvailable());
        menuItem.setPopular(request.isPopular());
        return shopMapper.toMenuItemResponse(menuItemRepository.save(menuItem));
    }

    @Transactional
    public MenuCategoryResponse updateMenuCategory(String shopId, String categoryId, UpdateMenuCategoryRequest request) {
        findOwnedShopOrThrow(shopId);
        MenuCategory category = menuCategoryRepository.findByIdAndShopId(categoryId, shopId)
                .orElseThrow(() -> new BusinessException(ErrorCode.NOT_FOUND, "Menu category not found"));
        category.setName(request.getName());
        category.setDescription(request.getDescription());
        if (request.getSortOrder() != null) {
            category.setSortOrder(request.getSortOrder());
        }
        MenuCategoryResponse response = shopMapper.toCategoryResponse(menuCategoryRepository.save(category));
        List<MenuItem> items = menuItemRepository.findByShopIdAndCategoryId(shopId, categoryId);
        response.setItems(items.stream().map(shopMapper::toMenuItemResponse).toList());
        return response;
    }

    @Transactional
    public void deleteMenuCategory(String shopId, String categoryId) {
        findOwnedShopOrThrow(shopId);
        MenuCategory category = menuCategoryRepository.findByIdAndShopId(categoryId, shopId)
                .orElseThrow(() -> new BusinessException(ErrorCode.NOT_FOUND, "Menu category not found"));
        List<MenuItem> items = menuItemRepository.findByShopIdAndCategoryId(shopId, categoryId);
        if (!items.isEmpty()) {
            throw new BusinessException(ErrorCode.CONFLICT, "Cannot delete category with menu items");
        }
        menuCategoryRepository.delete(category);
    }

    @Transactional(readOnly = true)
    public List<MenuCategoryResponse> getShopMenu(String shopId) {
        findShopOrThrow(shopId);
        List<MenuCategory> categories = menuCategoryRepository.findByShopIdOrderBySortOrderAsc(shopId);
        List<MenuItem> items = menuItemRepository.findByShopId(shopId);
        Map<String, List<MenuItemResponse>> itemsByCategory = items.stream()
                .map(shopMapper::toMenuItemResponse)
                .collect(Collectors.groupingBy(MenuItemResponse::getCategoryId));
        return categories.stream()
                .map(category -> {
                    MenuCategoryResponse response = shopMapper.toCategoryResponse(category);
                    response.setItems(itemsByCategory.getOrDefault(category.getId(), List.of()));
                    return response;
                })
                .toList();
    }

    @Transactional
    public void deleteMenuItem(String itemId) {
        MenuItem menuItem = menuItemRepository.findById(itemId)
                .orElseThrow(() -> new BusinessException(ErrorCode.MENU_ITEM_NOT_FOUND));
        findOwnedShopOrThrow(menuItem.getShopId());
        menuItemRepository.delete(menuItem);
    }

    @Transactional
    public FrequentlyOrderedItemResponse incrementFrequentOrder(String shopId, String itemId) {
        findShopOrThrow(shopId);
        MenuItem menuItem = menuItemRepository.findByIdAndShopId(itemId, shopId)
                .orElseThrow(() -> new BusinessException(ErrorCode.MENU_ITEM_NOT_FOUND));

        FrequentlyOrderedItem frequent = frequentlyOrderedItemRepository
                .findByShopIdAndMenuItemId(shopId, itemId)
                .orElseGet(() -> FrequentlyOrderedItem.builder()
                        .shopId(shopId)
                        .menuItemId(itemId)
                        .orderCount(0)
                        .build());

        frequent.setOrderCount(frequent.getOrderCount() + 1);
        frequentlyOrderedItemRepository.save(frequent);

        return toFrequentItemResponse(menuItem, frequent);
    }

    @Transactional(readOnly = true)
    public List<FrequentlyOrderedItemResponse> getFrequentlyOrderedItems(String shopId) {
        findShopOrThrow(shopId);
        List<FrequentlyOrderedItem> frequentItems =
                frequentlyOrderedItemRepository.findByShopIdOrderByOrderCountDesc(shopId);

        Map<String, MenuItem> menuItemsById = menuItemRepository.findByShopId(shopId).stream()
                .collect(Collectors.toMap(MenuItem::getId, item -> item));

        return frequentItems.stream()
                .map(frequent -> {
                    MenuItem menuItem = menuItemsById.get(frequent.getMenuItemId());
                    if (menuItem == null) {
                        return null;
                    }
                    return toFrequentItemResponse(menuItem, frequent);
                })
                .filter(item -> item != null)
                .toList();
    }

    private Shop findShopOrThrow(String shopId) {
        return shopRepository.findById(shopId)
                .orElseThrow(() -> new BusinessException(ErrorCode.SHOP_NOT_FOUND));
    }

    private Shop findOwnedShopOrThrow(String shopId) {
        Shop shop = findShopOrThrow(shopId);
        String currentUserId = SecurityUtils.getCurrentUserId();
        if (!shop.getOwnerId().equals(currentUserId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN, "Only the shop owner can modify this shop");
        }
        return shop;
    }

    private FrequentlyOrderedItemResponse toFrequentItemResponse(
            MenuItem menuItem, FrequentlyOrderedItem frequent) {
        return FrequentlyOrderedItemResponse.builder()
                .menuItemId(menuItem.getId())
                .name(menuItem.getName())
                .description(menuItem.getDescription())
                .price(menuItem.getPrice())
                .imageUrl(menuItem.getImageUrl())
                .available(menuItem.isAvailable())
                .popular(menuItem.isPopular())
                .orderCount(frequent.getOrderCount())
                .lastOrderedAt(frequent.getLastOrderedAt())
                .build();
    }
}

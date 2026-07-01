package com.smartsplit.shop.controller;

import com.smartsplit.common.dto.ApiResponse;
import com.smartsplit.common.dto.PageResponse;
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
import com.smartsplit.shop.service.ShopService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/shops")
@RequiredArgsConstructor
@Tag(name = "Shops", description = "Shop and menu management APIs")
public class ShopController {

    private final ShopService shopService;

    @PostMapping
    @Operation(summary = "Create a shop")
    public ResponseEntity<ApiResponse<ShopResponse>> createShop(
            @Valid @RequestBody CreateShopRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Shop created", shopService.createShop(request)));
    }

    @GetMapping
    @Operation(summary = "List shops with optional name filter")
    public ResponseEntity<ApiResponse<PageResponse<ShopResponse>>> listShops(
            @RequestParam(required = false) String name,
            @PageableDefault(size = 20, sort = "createdAt", direction = Sort.Direction.DESC) Pageable pageable) {
        return ResponseEntity.ok(ApiResponse.success(shopService.listShops(name, pageable)));
    }

    @GetMapping("/search")
    @Operation(summary = "Search shops by name or address")
    public ResponseEntity<ApiResponse<PageResponse<ShopResponse>>> searchShops(
            @RequestParam String q,
            @PageableDefault(size = 20, sort = "name") Pageable pageable) {
        return ResponseEntity.ok(ApiResponse.success(shopService.searchShops(q, pageable)));
    }

    @GetMapping("/{id}")
    @Operation(summary = "Get shop details with menu")
    public ResponseEntity<ApiResponse<ShopDetailResponse>> getShop(@PathVariable String id) {
        return ResponseEntity.ok(ApiResponse.success(shopService.getShopDetail(id)));
    }

    @PutMapping("/{id}")
    @Operation(summary = "Update a shop")
    public ResponseEntity<ApiResponse<ShopResponse>> updateShop(
            @PathVariable String id,
            @Valid @RequestBody UpdateShopRequest request) {
        return ResponseEntity.ok(ApiResponse.success("Shop updated", shopService.updateShop(id, request)));
    }

    @DeleteMapping("/{id}")
    @Operation(summary = "Delete a shop")
    public ResponseEntity<ApiResponse<Void>> deleteShop(@PathVariable String id) {
        shopService.deleteShop(id);
        return ResponseEntity.ok(ApiResponse.success("Shop deleted", null));
    }

    @GetMapping("/{id}/menu")
    @Operation(summary = "Get shop menu with categories and items")
    public ResponseEntity<ApiResponse<List<MenuCategoryResponse>>> getShopMenu(@PathVariable String id) {
        return ResponseEntity.ok(ApiResponse.success(shopService.getShopMenu(id)));
    }

    @PostMapping("/{id}/menu/categories")
    @Operation(summary = "Add a menu category")
    public ResponseEntity<ApiResponse<MenuCategoryResponse>> addMenuCategory(
            @PathVariable String id,
            @Valid @RequestBody CreateMenuCategoryRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Category added", shopService.addMenuCategory(id, request)));
    }

    @PutMapping("/{id}/menu/categories/{categoryId}")
    @Operation(summary = "Update a menu category")
    public ResponseEntity<ApiResponse<MenuCategoryResponse>> updateMenuCategory(
            @PathVariable String id,
            @PathVariable String categoryId,
            @Valid @RequestBody UpdateMenuCategoryRequest request) {
        return ResponseEntity.ok(ApiResponse.success(
                "Category updated", shopService.updateMenuCategory(id, categoryId, request)));
    }

    @DeleteMapping("/{id}/menu/categories/{categoryId}")
    @Operation(summary = "Delete a menu category")
    public ResponseEntity<ApiResponse<Void>> deleteMenuCategory(
            @PathVariable String id,
            @PathVariable String categoryId) {
        shopService.deleteMenuCategory(id, categoryId);
        return ResponseEntity.ok(ApiResponse.success("Category deleted", null));
    }

    @PostMapping("/{id}/menu/items")
    @Operation(summary = "Add a menu item")
    public ResponseEntity<ApiResponse<MenuItemResponse>> addMenuItem(
            @PathVariable String id,
            @Valid @RequestBody CreateMenuItemRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Menu item added", shopService.addMenuItem(id, request)));
    }

    @PutMapping("/menu/items/{itemId}")
    @Operation(summary = "Update a menu item")
    public ResponseEntity<ApiResponse<MenuItemResponse>> updateMenuItem(
            @PathVariable String itemId,
            @Valid @RequestBody UpdateMenuItemRequest request) {
        return ResponseEntity.ok(ApiResponse.success(
                "Menu item updated", shopService.updateMenuItem(itemId, request)));
    }

    @DeleteMapping("/menu/items/{itemId}")
    @Operation(summary = "Delete a menu item")
    public ResponseEntity<ApiResponse<Void>> deleteMenuItem(@PathVariable String itemId) {
        shopService.deleteMenuItem(itemId);
        return ResponseEntity.ok(ApiResponse.success("Menu item deleted", null));
    }

    @PostMapping("/{id}/orders/frequent/{itemId}")
    @Operation(summary = "Increment frequently ordered item count")
    public ResponseEntity<ApiResponse<FrequentlyOrderedItemResponse>> incrementFrequentOrder(
            @PathVariable String id,
            @PathVariable String itemId) {
        return ResponseEntity.ok(ApiResponse.success(
                "Frequent order tracked", shopService.incrementFrequentOrder(id, itemId)));
    }

    @GetMapping("/{id}/orders/frequent")
    @Operation(summary = "Get frequently ordered items")
    public ResponseEntity<ApiResponse<List<FrequentlyOrderedItemResponse>>> getFrequentlyOrderedItems(
            @PathVariable String id) {
        return ResponseEntity.ok(ApiResponse.success(shopService.getFrequentlyOrderedItems(id)));
    }
}

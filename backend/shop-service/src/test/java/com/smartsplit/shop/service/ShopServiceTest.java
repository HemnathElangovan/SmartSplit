package com.smartsplit.shop.service;

import com.smartsplit.shop.dto.request.CreateShopRequest;
import com.smartsplit.shop.entity.Shop;
import com.smartsplit.shop.mapper.ShopMapperImpl;
import com.smartsplit.shop.repository.FrequentlyOrderedItemRepository;
import com.smartsplit.shop.repository.MenuCategoryRepository;
import com.smartsplit.shop.repository.MenuItemRepository;
import com.smartsplit.shop.repository.ShopRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;

import java.math.BigDecimal;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class ShopServiceTest {

    @Mock
    private ShopRepository shopRepository;
    @Mock
    private MenuCategoryRepository menuCategoryRepository;
    @Mock
    private MenuItemRepository menuItemRepository;
    @Mock
    private FrequentlyOrderedItemRepository frequentlyOrderedItemRepository;

    private ShopService shopService;

    @BeforeEach
    void setUp() {
        shopService = new ShopService(
                shopRepository,
                menuCategoryRepository,
                menuItemRepository,
                frequentlyOrderedItemRepository,
                new ShopMapperImpl());
        SecurityContextHolder.getContext().setAuthentication(
                new UsernamePasswordAuthenticationToken("user-1", null));
    }

    @Test
    void createShop_shouldPersistAndReturnShop() {
        CreateShopRequest request = new CreateShopRequest();
        request.setName("Corner Cafe");
        request.setAddress("123 Main St");
        request.setLatitude(new BigDecimal("12.971600"));
        request.setLongitude(new BigDecimal("77.594600"));
        request.setMerchantUpi("cafe@upi");

        when(shopRepository.save(any())).thenAnswer(invocation -> {
            Shop shop = invocation.getArgument(0);
            shop.setId("shop-1");
            return shop;
        });

        var response = shopService.createShop(request);

        assertThat(response.getId()).isEqualTo("shop-1");
        assertThat(response.getOwnerId()).isEqualTo("user-1");
        assertThat(response.getName()).isEqualTo("Corner Cafe");
        assertThat(response.getMerchantUpi()).isEqualTo("cafe@upi");
    }
}

package com.smartsplit.shop.repository;

import com.smartsplit.shop.entity.FrequentlyOrderedItem;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface FrequentlyOrderedItemRepository extends JpaRepository<FrequentlyOrderedItem, String> {

    Optional<FrequentlyOrderedItem> findByShopIdAndMenuItemId(String shopId, String menuItemId);

    List<FrequentlyOrderedItem> findByShopIdOrderByOrderCountDesc(String shopId);
}

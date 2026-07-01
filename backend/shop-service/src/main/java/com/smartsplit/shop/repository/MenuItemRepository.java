package com.smartsplit.shop.repository;

import com.smartsplit.shop.entity.MenuItem;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface MenuItemRepository extends JpaRepository<MenuItem, String> {

    List<MenuItem> findByShopId(String shopId);

    List<MenuItem> findByShopIdAndCategoryId(String shopId, String categoryId);

    List<MenuItem> findByCategoryId(String categoryId);

    Optional<MenuItem> findByIdAndShopId(String id, String shopId);
}

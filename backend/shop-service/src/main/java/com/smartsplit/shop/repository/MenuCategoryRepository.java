package com.smartsplit.shop.repository;

import com.smartsplit.shop.entity.MenuCategory;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface MenuCategoryRepository extends JpaRepository<MenuCategory, String> {

    List<MenuCategory> findByShopIdOrderBySortOrderAsc(String shopId);

    Optional<MenuCategory> findByIdAndShopId(String id, String shopId);
}

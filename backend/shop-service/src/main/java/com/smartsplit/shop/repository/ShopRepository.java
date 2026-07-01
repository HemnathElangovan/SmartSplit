package com.smartsplit.shop.repository;

import com.smartsplit.shop.entity.Shop;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ShopRepository extends JpaRepository<Shop, String> {

    Page<Shop> findByNameContainingIgnoreCase(String name, Pageable pageable);

    Page<Shop> findByNameContainingIgnoreCaseOrAddressContainingIgnoreCase(
            String name, String address, Pageable pageable);
}

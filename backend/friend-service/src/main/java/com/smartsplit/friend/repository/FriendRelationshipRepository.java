package com.smartsplit.friend.repository;

import com.smartsplit.friend.entity.FriendRelationship;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface FriendRelationshipRepository extends JpaRepository<FriendRelationship, String> {

    Page<FriendRelationship> findByUserId(String userId, Pageable pageable);

    Page<FriendRelationship> findByUserIdAndFriendDisplayNameContainingIgnoreCase(
            String userId, String query, Pageable pageable);

    boolean existsByUserIdAndFriendUserId(String userId, String friendUserId);

    Optional<FriendRelationship> findByUserIdAndFriendUserId(String userId, String friendUserId);

    void deleteByUserIdAndFriendUserId(String userId, String friendUserId);
}

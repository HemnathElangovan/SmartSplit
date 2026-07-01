package com.smartsplit.auth.repository;

import com.smartsplit.auth.entity.User;
import com.smartsplit.auth.entity.UserStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;

public interface UserRepository extends JpaRepository<User, String> {

    Optional<User> findByEmail(String email);

    Optional<User> findByEmailAndStatus(String email, UserStatus status);

    boolean existsByEmail(String email);

    boolean existsByPhone(String phone);

    boolean existsByUsername(String username);

    @Query("""
            SELECT u FROM User u
            WHERE u.status = com.smartsplit.auth.entity.UserStatus.ACTIVE
              AND u.id <> :excludeUserId
              AND (
                LOWER(u.email) LIKE LOWER(CONCAT('%', :query, '%'))
                OR LOWER(u.displayName) LIKE LOWER(CONCAT('%', :query, '%'))
                OR (u.username IS NOT NULL AND LOWER(u.username) LIKE LOWER(CONCAT('%', :query, '%')))
                OR (u.phone IS NOT NULL AND u.phone LIKE CONCAT('%', :query, '%'))
              )
            """)
    Page<User> searchActiveUsers(
            @Param("query") String query,
            @Param("excludeUserId") String excludeUserId,
            Pageable pageable);
}

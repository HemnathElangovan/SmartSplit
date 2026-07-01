package com.smartsplit.expense.repository;

import com.smartsplit.expense.entity.FriendBalance;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface FriendBalanceRepository extends JpaRepository<FriendBalance, String> {

    Optional<FriendBalance> findByUserIdAndFriendUserId(String userId, String friendUserId);

    List<FriendBalance> findByUserId(String userId);
}

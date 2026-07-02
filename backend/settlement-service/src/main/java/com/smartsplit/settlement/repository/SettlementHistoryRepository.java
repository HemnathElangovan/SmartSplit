package com.smartsplit.settlement.repository;

import com.smartsplit.settlement.entity.SettlementHistory;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

/**
 * Persistence layer for {@link SettlementHistory} entities.
 */
public interface SettlementHistoryRepository extends JpaRepository<SettlementHistory, String> {

    List<SettlementHistory> findByGroupIdOrderByCreatedAtDesc(String groupId);
}

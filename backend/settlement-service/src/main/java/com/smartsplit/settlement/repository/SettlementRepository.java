package com.smartsplit.settlement.repository;

import com.smartsplit.settlement.entity.Settlement;
import com.smartsplit.settlement.entity.SettlementStatus;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

/**
 * Persistence layer for {@link Settlement} entities.
 */
public interface SettlementRepository extends JpaRepository<Settlement, String> {

    List<Settlement> findByGroupIdAndStatusInOrderByCreatedAtDesc(String groupId, List<SettlementStatus> statuses);

    List<Settlement> findByGroupIdOrderByCreatedAtDesc(String groupId);

    Optional<Settlement> findByIdAndCreatedBy(String id, String createdBy);
}

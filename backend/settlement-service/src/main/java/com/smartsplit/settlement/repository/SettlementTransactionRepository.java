package com.smartsplit.settlement.repository;

import com.smartsplit.settlement.entity.SettlementTransaction;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

/**
 * Persistence layer for {@link SettlementTransaction} entities.
 */
public interface SettlementTransactionRepository extends JpaRepository<SettlementTransaction, String> {

    List<SettlementTransaction> findBySettlementId(String settlementId);
}

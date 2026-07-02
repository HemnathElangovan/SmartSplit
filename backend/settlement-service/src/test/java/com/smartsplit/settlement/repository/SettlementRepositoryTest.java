package com.smartsplit.settlement.repository;

import com.smartsplit.settlement.entity.Settlement;
import com.smartsplit.settlement.entity.SettlementAlgorithm;
import com.smartsplit.settlement.entity.SettlementStatus;
import com.smartsplit.settlement.entity.SettlementTransaction;
import com.smartsplit.settlement.entity.SettlementTransactionStatus;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.orm.jpa.DataJpaTest;
import org.springframework.test.context.ActiveProfiles;

import java.math.BigDecimal;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * Repository tests for settlement persistence.
 */
@DataJpaTest
@ActiveProfiles("test")
class SettlementRepositoryTest {

    @Autowired
    private SettlementRepository settlementRepository;

    @Test
    void savesSettlementWithTransactions() {
        Settlement settlement = Settlement.builder()
                .groupId("group-1")
                .createdBy("user-1")
                .status(SettlementStatus.PENDING)
                .totalAmount(new BigDecimal("100.00"))
                .optimizedAmount(new BigDecimal("100.00"))
                .algorithmUsed(SettlementAlgorithm.MINIMUM_CASH_FLOW)
                .build();

        SettlementTransaction transaction = SettlementTransaction.builder()
                .payerId("user-2")
                .receiverId("user-1")
                .amount(new BigDecimal("100.00"))
                .status(SettlementTransactionStatus.PENDING)
                .build();
        transaction.setSettlement(settlement);
        settlement.setTransactions(List.of(transaction));

        Settlement saved = settlementRepository.save(settlement);

        assertThat(saved.getId()).isNotNull();
        assertThat(saved.getTransactions()).hasSize(1);
        assertThat(settlementRepository.findByGroupIdAndStatusInOrderByCreatedAtDesc(
                "group-1", List.of(SettlementStatus.PENDING))).hasSize(1);
    }
}

package com.smartsplit.settlement.service;

import com.smartsplit.common.dto.ApiResponse;
import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.common.exception.ErrorCode;
import com.smartsplit.settlement.client.ExpenseBalanceClient;
import com.smartsplit.settlement.client.dto.GroupBalanceClientResponse;
import com.smartsplit.settlement.client.dto.GroupBalanceEntryClientResponse;
import com.smartsplit.settlement.dto.request.SettlementPreviewRequest;
import com.smartsplit.settlement.dto.request.SettlementRequest;
import com.smartsplit.settlement.dto.response.SettlementPreviewResponse;
import com.smartsplit.settlement.dto.response.SettlementSummaryResponse;
import com.smartsplit.settlement.entity.Settlement;
import com.smartsplit.settlement.entity.SettlementAlgorithm;
import com.smartsplit.settlement.entity.SettlementStatus;
import com.smartsplit.settlement.entity.SettlementTransaction;
import com.smartsplit.settlement.mapper.SettlementMapper;
import com.smartsplit.settlement.mapper.SettlementMapperImpl;
import com.smartsplit.settlement.repository.SettlementHistoryRepository;
import com.smartsplit.settlement.repository.SettlementRepository;
import com.smartsplit.settlement.service.strategy.MinimumCashFlowStrategy;
import com.smartsplit.settlement.service.strategy.SettlementStrategyFactory;
import com.smartsplit.settlement.util.BalanceLedger;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * Unit tests for {@link SettlementService}.
 */
@ExtendWith(MockitoExtension.class)
class SettlementServiceTest {

    @Mock
    private SettlementRepository settlementRepository;

    @Mock
    private SettlementHistoryRepository settlementHistoryRepository;

    @Mock
    private ExpenseBalanceClient expenseBalanceClient;

    private SettlementService settlementService;

    @BeforeEach
    void setUp() {
        SettlementMapper mapper = new SettlementMapperImpl();
        SettlementStrategyFactory strategyFactory = new SettlementStrategyFactory(
                new MinimumCashFlowStrategy(),
                new com.smartsplit.settlement.service.strategy.ByppayStrategy(),
                new com.smartsplit.settlement.service.strategy.DirectSettlementStrategy());
        settlementService = new SettlementService(
                settlementRepository,
                settlementHistoryRepository,
                strategyFactory,
                expenseBalanceClient,
                mapper);
    }

    @Test
    void previewSettlementReturnsOptimizedInstructions() {
        mockGroupBalance(debt("user-a", "user-b", "50.00"));

        SettlementPreviewResponse response = settlementService.previewSettlement(
                SettlementPreviewRequest.builder()
                        .groupId("group-1")
                        .algorithm(SettlementAlgorithm.MINIMUM_CASH_FLOW)
                        .build(),
                "user-a");

        assertThat(response.getGroupId()).isEqualTo("group-1");
        assertThat(response.getTransactions()).hasSize(1);
        assertThat(response.getAfterTransactionCount()).isEqualTo(1);
    }

    @Test
    void createSettlementPersistsSettlementAndTransactions() {
        mockGroupBalance(debt("user-a", "user-b", "75.00"));
        when(settlementRepository.save(any(Settlement.class))).thenAnswer(invocation -> {
            Settlement settlement = invocation.getArgument(0);
            settlement.setId("settlement-1");
            return settlement;
        });

        SettlementSummaryResponse response = settlementService.createSettlement(
                SettlementRequest.builder()
                        .groupId("group-1")
                        .algorithm(SettlementAlgorithm.MINIMUM_CASH_FLOW)
                        .build(),
                "user-a");

        assertThat(response.getId()).isEqualTo("settlement-1");
        assertThat(response.getStatus()).isEqualTo(SettlementStatus.PENDING);
        assertThat(response.getTransactionCount()).isEqualTo(1);

        ArgumentCaptor<Settlement> captor = ArgumentCaptor.forClass(Settlement.class);
        verify(settlementRepository).save(captor.capture());
        assertThat(captor.getValue().getTransactions()).hasSize(1);
    }

    @Test
    void createSettlementFailsWhenNoBalances() {
        mockGroupBalance();

        assertThatThrownBy(() -> settlementService.createSettlement(
                        SettlementRequest.builder()
                                .groupId("group-1")
                                .algorithm(SettlementAlgorithm.MINIMUM_CASH_FLOW)
                                .build(),
                        "user-a"))
                .isInstanceOf(BusinessException.class)
                .extracting("errorCode")
                .isEqualTo(ErrorCode.SETTLEMENT_NO_BALANCES);
    }

    @Test
    void confirmSettlementAppliesBalancesAndCreatesHistory() {
        Settlement settlement = pendingSettlement();
        when(settlementRepository.findByIdAndCreatedBy("settlement-1", "user-a"))
                .thenReturn(Optional.of(settlement));
        when(settlementRepository.save(any(Settlement.class))).thenAnswer(invocation -> invocation.getArgument(0));
        when(expenseBalanceClient.applySettlement(eq("group-1"), any()))
                .thenReturn(ApiResponse.success("Settlement applied", null));
        mockGroupBalance(debt("user-a", "user-b", "40.00"));

        SettlementSummaryResponse response = settlementService.confirmSettlement("settlement-1", "user-a");

        assertThat(response.getStatus()).isEqualTo(SettlementStatus.COMPLETED);
        verify(expenseBalanceClient).applySettlement(eq("group-1"), any());
        verify(settlementHistoryRepository).save(any());
    }

    @Test
    void cancelSettlementMarksSettlementCancelled() {
        Settlement settlement = pendingSettlement();
        when(settlementRepository.findByIdAndCreatedBy("settlement-1", "user-a"))
                .thenReturn(Optional.of(settlement));
        when(settlementRepository.save(any(Settlement.class))).thenAnswer(invocation -> invocation.getArgument(0));

        SettlementSummaryResponse response = settlementService.cancelSettlement("settlement-1", "user-a");

        assertThat(response.getStatus()).isEqualTo(SettlementStatus.CANCELLED);
    }

    private void mockGroupBalance(GroupBalanceEntryClientResponse... debts) {
        GroupBalanceClientResponse balance = GroupBalanceClientResponse.builder()
                .groupId("group-1")
                .currency("USD")
                .netBalanceForCurrentUser(BigDecimal.ZERO)
                .debts(List.of(debts))
                .build();
        when(expenseBalanceClient.getGroupBalance("group-1"))
                .thenReturn(ApiResponse.success(balance));
    }

    private GroupBalanceEntryClientResponse debt(String debtorId, String creditorId, String amount) {
        return GroupBalanceEntryClientResponse.builder()
                .debtorId(debtorId)
                .creditorId(creditorId)
                .amount(new BigDecimal(amount))
                .currency("USD")
                .build();
    }

    private Settlement pendingSettlement() {
        SettlementTransaction transaction = SettlementTransaction.builder()
                .payerId("user-a")
                .receiverId("user-b")
                .amount(new BigDecimal("40.00"))
                .build();
        Settlement settlement = Settlement.builder()
                .id("settlement-1")
                .groupId("group-1")
                .createdBy("user-a")
                .status(SettlementStatus.PENDING)
                .algorithmUsed(SettlementAlgorithm.MINIMUM_CASH_FLOW)
                .totalAmount(new BigDecimal("40.00"))
                .optimizedAmount(new BigDecimal("40.00"))
                .transactions(new java.util.ArrayList<>(List.of(transaction)))
                .build();
        transaction.setSettlement(settlement);
        return settlement;
    }
}

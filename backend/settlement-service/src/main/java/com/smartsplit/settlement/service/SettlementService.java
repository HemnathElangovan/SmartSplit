package com.smartsplit.settlement.service;

import com.smartsplit.common.dto.ApiResponse;
import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.common.exception.ErrorCode;
import com.smartsplit.settlement.client.ExpenseBalanceClient;
import com.smartsplit.settlement.client.dto.ApplySettlementClientRequest;
import com.smartsplit.settlement.client.dto.GroupBalanceClientResponse;
import com.smartsplit.settlement.client.dto.SettlementPaymentClientEntry;
import com.smartsplit.settlement.dto.request.SettlementPreviewRequest;
import com.smartsplit.settlement.dto.request.SettlementRequest;
import com.smartsplit.settlement.dto.response.CurrentSettlementResponse;
import com.smartsplit.settlement.dto.response.OutstandingBalanceResponse;
import com.smartsplit.settlement.dto.response.SettlementHistoryResponse;
import com.smartsplit.settlement.dto.response.SettlementPreviewResponse;
import com.smartsplit.settlement.dto.response.SettlementResponse;
import com.smartsplit.settlement.dto.response.SettlementSummaryResponse;
import com.smartsplit.settlement.dto.response.SettlementTransactionResponse;
import com.smartsplit.settlement.entity.PaymentMethod;
import com.smartsplit.settlement.entity.Settlement;
import com.smartsplit.settlement.entity.SettlementAlgorithm;
import com.smartsplit.settlement.entity.SettlementHistory;
import com.smartsplit.settlement.entity.SettlementStatus;
import com.smartsplit.settlement.entity.SettlementTransaction;
import com.smartsplit.settlement.entity.SettlementTransactionStatus;
import com.smartsplit.settlement.mapper.SettlementMapper;
import com.smartsplit.settlement.repository.SettlementHistoryRepository;
import com.smartsplit.settlement.repository.SettlementRepository;
import com.smartsplit.settlement.service.strategy.SettlementInstruction;
import com.smartsplit.settlement.service.strategy.SettlementResult;
import com.smartsplit.settlement.service.strategy.SettlementStrategy;
import com.smartsplit.settlement.service.strategy.SettlementStrategyFactory;
import com.smartsplit.settlement.util.BalanceLedger;
import feign.FeignException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

/**
 * Core business logic for group settlement lifecycle management.
 */
@Service
@RequiredArgsConstructor
public class SettlementService {

    private static final List<SettlementStatus> ACTIVE_STATUSES = List.of(
            SettlementStatus.PENDING, SettlementStatus.PARTIALLY_COMPLETED);

    private final SettlementRepository settlementRepository;
    private final SettlementHistoryRepository settlementHistoryRepository;
    private final SettlementStrategyFactory strategyFactory;
    private final ExpenseBalanceClient expenseBalanceClient;
    private final SettlementMapper settlementMapper;

    /**
     * Previews optimized settlement instructions without persisting data.
     *
     * @param request preview request
     * @param userId  authenticated user id
     * @return preview response
     */
    @Transactional(readOnly = true)
    public SettlementPreviewResponse previewSettlement(SettlementPreviewRequest request, String userId) {
        BalanceLedger ledger = fetchBalanceLedger(request.getGroupId(), userId);
        SettlementResult result = calculate(request.getAlgorithm(), ledger);
        return buildPreviewResponse(request.getGroupId(), request.getAlgorithm(), ledger.getCurrency(), result);
    }

    /**
     * Creates and persists a settlement with generated transactions.
     *
     * @param request settlement creation request
     * @param userId  authenticated user id
     * @return created settlement summary
     */
    @Transactional
    public SettlementSummaryResponse createSettlement(SettlementRequest request, String userId) {
        BalanceLedger ledger = fetchBalanceLedger(request.getGroupId(), userId);
        SettlementResult result = calculate(request.getAlgorithm(), ledger);

        if (result.getTransactions().isEmpty()) {
            throw new BusinessException(ErrorCode.SETTLEMENT_NO_BALANCES);
        }

        PaymentMethod paymentMethod = request.getPaymentMethod() != null
                ? request.getPaymentMethod()
                : PaymentMethod.MANUAL;

        Settlement settlement = Settlement.builder()
                .groupId(request.getGroupId())
                .createdBy(userId)
                .status(SettlementStatus.PENDING)
                .totalAmount(result.getTotalAmount())
                .optimizedAmount(result.getOptimizedAmount())
                .algorithmUsed(request.getAlgorithm())
                .build();

        List<SettlementTransaction> transactions = new ArrayList<>();
        for (SettlementInstruction instruction : result.getTransactions()) {
            SettlementTransaction transaction = settlementMapper.toTransactionEntity(instruction);
            transaction.setPaymentMethod(paymentMethod);
            transaction.setSettlement(settlement);
            transactions.add(transaction);
        }
        settlement.setTransactions(transactions);

        Settlement saved = settlementRepository.save(settlement);
        return settlementMapper.toSummaryWithCount(saved);
    }

    /**
     * Confirms a settlement, applies balance changes, and records history.
     *
     * @param settlementId settlement identifier
     * @param userId       authenticated user id
     * @return confirmed settlement summary
     */
    @Transactional
    public SettlementSummaryResponse confirmSettlement(String settlementId, String userId) {
        Settlement settlement = settlementRepository.findByIdAndCreatedBy(settlementId, userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.SETTLEMENT_NOT_FOUND));

        if (settlement.getStatus() == SettlementStatus.COMPLETED) {
            throw new BusinessException(ErrorCode.SETTLEMENT_ALREADY_COMPLETED);
        }
        if (settlement.getStatus() == SettlementStatus.CANCELLED) {
            throw new BusinessException(ErrorCode.SETTLEMENT_ALREADY_CANCELLED);
        }

        BalanceLedger ledger = fetchBalanceLedger(settlement.getGroupId(), userId);
        SettlementResult previewResult = calculate(settlement.getAlgorithmUsed(), ledger);

        applyBalances(settlement, ledger.getCurrency());

        Instant completedAt = Instant.now();
        for (SettlementTransaction transaction : settlement.getTransactions()) {
            transaction.setStatus(SettlementTransactionStatus.COMPLETED);
            transaction.setCompletedAt(completedAt);
        }

        settlement.setStatus(SettlementStatus.COMPLETED);
        Settlement saved = settlementRepository.save(settlement);

        SettlementHistory history = SettlementHistory.builder()
                .groupId(settlement.getGroupId())
                .algorithm(settlement.getAlgorithmUsed())
                .beforeTransactionCount(previewResult.getBeforeTransactionCount())
                .afterTransactionCount(previewResult.getAfterTransactionCount())
                .moneySaved(previewResult.getMoneySaved())
                .build();
        settlementHistoryRepository.save(history);

        return settlementMapper.toSummaryWithCount(saved);
    }

    /**
     * Cancels a pending settlement.
     *
     * @param settlementId settlement identifier
     * @param userId       authenticated user id
     * @return cancelled settlement summary
     */
    @Transactional
    public SettlementSummaryResponse cancelSettlement(String settlementId, String userId) {
        Settlement settlement = settlementRepository.findByIdAndCreatedBy(settlementId, userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.SETTLEMENT_NOT_FOUND));

        if (settlement.getStatus() == SettlementStatus.COMPLETED) {
            throw new BusinessException(ErrorCode.SETTLEMENT_ALREADY_COMPLETED);
        }
        if (settlement.getStatus() == SettlementStatus.CANCELLED) {
            throw new BusinessException(ErrorCode.SETTLEMENT_ALREADY_CANCELLED);
        }

        for (SettlementTransaction transaction : settlement.getTransactions()) {
            transaction.setStatus(SettlementTransactionStatus.CANCELLED);
        }
        settlement.setStatus(SettlementStatus.CANCELLED);

        Settlement saved = settlementRepository.save(settlement);
        return settlementMapper.toSummaryWithCount(saved);
    }

    /**
     * Returns settlement optimization history for a group.
     *
     * @param groupId group identifier
     * @return historical records
     */
    @Transactional(readOnly = true)
    public List<SettlementHistoryResponse> getSettlementHistory(String groupId) {
        return settlementMapper.toHistoryResponses(
                settlementHistoryRepository.findByGroupIdOrderByCreatedAtDesc(groupId));
    }

    /**
     * Returns active settlements, outstanding balances, and summary metrics for a group.
     *
     * @param groupId group identifier
     * @param userId  authenticated user id
     * @return current settlement view
     */
    @Transactional(readOnly = true)
    public CurrentSettlementResponse getCurrentSettlement(String groupId, String userId) {
        GroupBalanceClientResponse balance = fetchGroupBalance(groupId, userId);
        List<OutstandingBalanceResponse> outstandingBalances =
                settlementMapper.toOutstandingBalances(balance.getDebts());

        List<Settlement> activeSettlements =
                settlementRepository.findByGroupIdAndStatusInOrderByCreatedAtDesc(groupId, ACTIVE_STATUSES);
        List<SettlementSummaryResponse> currentSettlements = activeSettlements.stream()
                .map(settlementMapper::toSummaryWithCount)
                .toList();

        SettlementSummaryResponse summary = buildAggregateSummary(groupId, activeSettlements, outstandingBalances);

        return CurrentSettlementResponse.builder()
                .groupId(groupId)
                .currency(balance.getCurrency())
                .netBalanceForCurrentUser(balance.getNetBalanceForCurrentUser())
                .outstandingBalances(outstandingBalances)
                .currentSettlements(currentSettlements)
                .summary(summary)
                .build();
    }

    /**
     * Returns a settlement by id for the authenticated creator.
     *
     * @param settlementId settlement identifier
     * @param userId       authenticated user id
     * @return settlement details
     */
    @Transactional(readOnly = true)
    public SettlementResponse getSettlementById(String settlementId, String userId) {
        Settlement settlement = settlementRepository.findByIdAndCreatedBy(settlementId, userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.SETTLEMENT_NOT_FOUND));
        SettlementResponse response = settlementMapper.toResponse(settlement);
        response.setTransactions(settlementMapper.toTransactionResponses(settlement.getTransactions()));
        return response;
    }

    private SettlementResult calculate(SettlementAlgorithm algorithm, BalanceLedger ledger) {
        SettlementStrategy strategy = strategyFactory.getStrategy(algorithm);
        try {
            return strategy.calculate(ledger);
        } catch (UnsupportedOperationException ex) {
            throw new BusinessException(ErrorCode.SETTLEMENT_ALGORITHM_UNSUPPORTED);
        }
    }

    private BalanceLedger fetchBalanceLedger(String groupId, String userId) {
        GroupBalanceClientResponse balance = fetchGroupBalance(groupId, userId);
        BalanceLedger ledger = settlementMapper.toLedger(balance);
        ledger.setGroupId(groupId);
        if (ledger.getCurrency() == null) {
            ledger.setCurrency("USD");
        }
        return ledger;
    }

    private GroupBalanceClientResponse fetchGroupBalance(String groupId, String userId) {
        try {
            ApiResponse<GroupBalanceClientResponse> response = expenseBalanceClient.getGroupBalance(groupId);
            if (response == null || !response.isSuccess() || response.getData() == null) {
                throw new BusinessException(ErrorCode.EXPENSE_SERVICE_UNAVAILABLE);
            }
            return response.getData();
        } catch (FeignException ex) {
            throw new BusinessException(ErrorCode.EXPENSE_SERVICE_UNAVAILABLE);
        }
    }

    private void applyBalances(Settlement settlement, String currency) {
        List<SettlementPaymentClientEntry> payments = settlement.getTransactions().stream()
                .map(transaction -> SettlementPaymentClientEntry.builder()
                        .payerId(transaction.getPayerId())
                        .receiverId(transaction.getReceiverId())
                        .amount(transaction.getAmount())
                        .build())
                .toList();

        ApplySettlementClientRequest request = ApplySettlementClientRequest.builder()
                .currency(currency)
                .payments(payments)
                .build();

        try {
            ApiResponse<Void> response =
                    expenseBalanceClient.applySettlement(settlement.getGroupId(), request);
            if (response == null || !response.isSuccess()) {
                throw new BusinessException(ErrorCode.EXPENSE_SERVICE_UNAVAILABLE);
            }
        } catch (FeignException ex) {
            throw new BusinessException(ErrorCode.EXPENSE_SERVICE_UNAVAILABLE);
        }
    }

    private SettlementPreviewResponse buildPreviewResponse(
            String groupId,
            SettlementAlgorithm algorithm,
            String currency,
            SettlementResult result) {
        List<SettlementTransactionResponse> transactions = result.getTransactions().stream()
                .map(instruction -> SettlementTransactionResponse.builder()
                        .payerId(instruction.getPayerId())
                        .receiverId(instruction.getReceiverId())
                        .amount(instruction.getAmount())
                        .status(SettlementTransactionStatus.PENDING)
                        .paymentMethod(PaymentMethod.MANUAL)
                        .build())
                .toList();

        return SettlementPreviewResponse.builder()
                .groupId(groupId)
                .algorithm(algorithm)
                .currency(currency)
                .totalAmount(result.getTotalAmount())
                .optimizedAmount(result.getOptimizedAmount())
                .beforeTransactionCount(result.getBeforeTransactionCount())
                .afterTransactionCount(result.getAfterTransactionCount())
                .moneySaved(result.getMoneySaved())
                .transactions(transactions)
                .build();
    }

    private SettlementSummaryResponse buildAggregateSummary(
            String groupId,
            List<Settlement> activeSettlements,
            List<OutstandingBalanceResponse> outstandingBalances) {
        BigDecimal outstandingTotal = outstandingBalances.stream()
                .map(OutstandingBalanceResponse::getAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        BigDecimal pendingSettlementTotal = activeSettlements.stream()
                .map(Settlement::getOptimizedAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        return SettlementSummaryResponse.builder()
                .groupId(groupId)
                .status(activeSettlements.isEmpty() ? null : activeSettlements.getFirst().getStatus())
                .totalAmount(outstandingTotal)
                .optimizedAmount(pendingSettlementTotal)
                .transactionCount(activeSettlements.stream()
                        .mapToInt(settlement -> settlement.getTransactions().size())
                        .sum())
                .build();
    }
}

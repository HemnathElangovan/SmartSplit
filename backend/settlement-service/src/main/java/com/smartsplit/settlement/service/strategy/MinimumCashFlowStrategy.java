package com.smartsplit.settlement.service.strategy;

import com.smartsplit.settlement.util.BalanceLedger;
import com.smartsplit.settlement.util.MoneyUtils;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.PriorityQueue;

/**
 * Implements the classic minimum cash flow algorithm to minimize the number of payments.
 */
@Component
public class MinimumCashFlowStrategy implements SettlementStrategy {

    @Override
    public SettlementResult calculate(BalanceLedger ledger) {
        Map<String, BigDecimal> netBalances = ledger.toNetBalances();
        int beforeCount = ledger.getDebts().size();

        PriorityQueue<BalanceNode> creditors = new PriorityQueue<>(
                Comparator.comparing(BalanceNode::amount).reversed());
        PriorityQueue<BalanceNode> debtors = new PriorityQueue<>(
                Comparator.comparing(BalanceNode::amount).reversed());

        for (Map.Entry<String, BigDecimal> entry : netBalances.entrySet()) {
            BigDecimal scaled = MoneyUtils.scale(entry.getValue());
            if (scaled.compareTo(BigDecimal.ZERO) > 0) {
                creditors.add(new BalanceNode(entry.getKey(), scaled));
            } else if (scaled.compareTo(BigDecimal.ZERO) < 0) {
                debtors.add(new BalanceNode(entry.getKey(), scaled.abs()));
            }
        }

        List<SettlementInstruction> instructions = new ArrayList<>();
        BigDecimal totalAmount = BigDecimal.ZERO;

        while (!creditors.isEmpty() && !debtors.isEmpty()) {
            BalanceNode creditor = creditors.poll();
            BalanceNode debtor = debtors.poll();
            BigDecimal amount = creditor.amount.min(debtor.amount);
            amount = MoneyUtils.scale(amount);

            if (!MoneyUtils.isZero(amount)) {
                instructions.add(SettlementInstruction.builder()
                        .payerId(debtor.userId)
                        .receiverId(creditor.userId)
                        .amount(amount)
                        .build());
                totalAmount = totalAmount.add(amount);
            }

            BigDecimal remainingCreditor = creditor.amount.subtract(amount);
            BigDecimal remainingDebtor = debtor.amount.subtract(amount);

            if (remainingCreditor.compareTo(BigDecimal.ZERO) > 0) {
                creditors.add(new BalanceNode(creditor.userId, remainingCreditor));
            }
            if (remainingDebtor.compareTo(BigDecimal.ZERO) > 0) {
                debtors.add(new BalanceNode(debtor.userId, remainingDebtor));
            }
        }

        totalAmount = MoneyUtils.scale(totalAmount);
        int afterCount = instructions.size();
        int transactionsSaved = Math.max(0, beforeCount - afterCount);

        return SettlementResult.builder()
                .transactions(instructions)
                .beforeTransactionCount(beforeCount)
                .afterTransactionCount(afterCount)
                .totalAmount(totalAmount)
                .optimizedAmount(totalAmount)
                .moneySaved(MoneyUtils.scale(BigDecimal.valueOf(transactionsSaved)))
                .build();
    }

    private record BalanceNode(String userId, BigDecimal amount) {
    }
}

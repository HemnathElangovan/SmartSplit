package com.smartsplit.settlement.service.strategy;

import com.smartsplit.settlement.util.BalanceLedger;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * Unit tests for the minimum cash flow settlement algorithm.
 */
class MinimumCashFlowStrategyTest {

    private final MinimumCashFlowStrategy strategy = new MinimumCashFlowStrategy();

    @Test
    void emptyGroupProducesNoTransactions() {
        BalanceLedger ledger = BalanceLedger.builder()
                .groupId("group-1")
                .currency("USD")
                .debts(List.of())
                .build();

        SettlementResult result = strategy.calculate(ledger);

        assertThat(result.getTransactions()).isEmpty();
        assertThat(result.getBeforeTransactionCount()).isZero();
        assertThat(result.getAfterTransactionCount()).isZero();
        assertThat(result.getTotalAmount()).isEqualByComparingTo("0.00");
    }

    @Test
    void oneMemberWithNoDebtsProducesNoTransactions() {
        BalanceLedger ledger = BalanceLedger.builder()
                .groupId("group-1")
                .currency("USD")
                .debts(List.of())
                .build();

        SettlementResult result = strategy.calculate(ledger);

        assertThat(result.getTransactions()).isEmpty();
    }

    @Test
    void twoMembersSettlesWithSingleTransaction() {
        BalanceLedger ledger = ledgerWithDebts(
                debt("user-a", "user-b", "100.00"));

        SettlementResult result = strategy.calculate(ledger);

        assertThat(result.getTransactions()).hasSize(1);
        assertThat(result.getTransactions().getFirst().getPayerId()).isEqualTo("user-a");
        assertThat(result.getTransactions().getFirst().getReceiverId()).isEqualTo("user-b");
        assertThat(result.getTransactions().getFirst().getAmount()).isEqualByComparingTo("100.00");
        assertThat(result.getAfterTransactionCount()).isEqualTo(1);
    }

    @Test
    void threeMembersMinimizesTransactions() {
        BalanceLedger ledger = ledgerWithDebts(
                debt("user-a", "user-c", "30.00"),
                debt("user-b", "user-c", "20.00"));

        SettlementResult result = strategy.calculate(ledger);

        assertThat(result.getTransactions()).hasSize(2);
        assertThat(result.getTotalAmount()).isEqualByComparingTo("50.00");
        assertThat(result.getAfterTransactionCount()).isLessThanOrEqualTo(result.getBeforeTransactionCount());
    }

    @Test
    void circularDebtIsOptimized() {
        BalanceLedger ledger = ledgerWithDebts(
                debt("user-a", "user-b", "100.00"),
                debt("user-b", "user-c", "100.00"),
                debt("user-c", "user-a", "100.00"));

        SettlementResult result = strategy.calculate(ledger);

        assertThat(result.getTransactions()).isEmpty();
        assertThat(result.getTotalAmount()).isEqualByComparingTo("0.00");
    }

    @Test
    void largeGroupReducesTransactionCount() {
        List<BalanceLedger.DebtEntry> debts = new ArrayList<>();
        for (int i = 0; i < 19; i++) {
            debts.add(debt("user-" + i, "user-" + (i + 1), "10.00"));
        }

        SettlementResult result = strategy.calculate(BalanceLedger.builder()
                .groupId("group-1")
                .currency("USD")
                .debts(debts)
                .build());

        assertThat(result.getBeforeTransactionCount()).isEqualTo(19);
        assertThat(result.getAfterTransactionCount()).isEqualTo(1);
        assertThat(result.getTotalAmount()).isEqualByComparingTo("10.00");
    }

    private BalanceLedger ledgerWithDebts(BalanceLedger.DebtEntry... debts) {
        return BalanceLedger.builder()
                .groupId("group-1")
                .currency("USD")
                .debts(List.of(debts))
                .build();
    }

    private BalanceLedger.DebtEntry debt(String debtorId, String creditorId, String amount) {
        return BalanceLedger.DebtEntry.builder()
                .debtorId(debtorId)
                .creditorId(creditorId)
                .amount(new BigDecimal(amount))
                .currency("USD")
                .build();
    }
}

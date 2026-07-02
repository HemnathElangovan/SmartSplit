package com.smartsplit.settlement.util;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Value object representing outstanding group debts and derived net member balances.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class BalanceLedger {

    private String groupId;
    private String currency;

    @Builder.Default
    private List<DebtEntry> debts = new ArrayList<>();

    /**
     * Builds a net balance map where positive values indicate amount owed to the member
     * and negative values indicate amount the member owes.
     *
     * @return net balances keyed by user id
     */
    public Map<String, BigDecimal> toNetBalances() {
        Map<String, BigDecimal> netBalances = new HashMap<>();
        for (DebtEntry debt : debts) {
            netBalances.merge(debt.getDebtorId(), debt.getAmount().negate(), BigDecimal::add);
            netBalances.merge(debt.getCreditorId(), debt.getAmount(), BigDecimal::add);
        }
        return netBalances;
    }

    /**
     * Single directional debt between two group members.
     */
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class DebtEntry {

        private String debtorId;
        private String creditorId;
        private BigDecimal amount;
        private String currency;
        private Instant updatedAt;
    }
}

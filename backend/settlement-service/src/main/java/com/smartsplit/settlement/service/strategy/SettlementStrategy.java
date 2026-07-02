package com.smartsplit.settlement.service.strategy;

import com.smartsplit.settlement.util.BalanceLedger;

/**
 * Contract for settlement optimization algorithms.
 */
public interface SettlementStrategy {

    /**
     * Calculates optimized payment instructions from outstanding group balances.
     *
     * @param ledger outstanding balance ledger for a group
     * @return optimized settlement result
     */
    SettlementResult calculate(BalanceLedger ledger);
}

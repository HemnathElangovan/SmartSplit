package com.smartsplit.settlement.service.strategy;

import com.smartsplit.settlement.util.BalanceLedger;
import org.springframework.stereotype.Component;

/**
 * Placeholder for the direct settlement algorithm.
 */
@Component
public class DirectSettlementStrategy implements SettlementStrategy {

    @Override
    public SettlementResult calculate(BalanceLedger ledger) {
        throw new UnsupportedOperationException("DIRECT algorithm is not implemented yet");
    }
}

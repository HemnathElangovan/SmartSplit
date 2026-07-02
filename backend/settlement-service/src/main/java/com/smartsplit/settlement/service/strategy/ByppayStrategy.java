package com.smartsplit.settlement.service.strategy;

import com.smartsplit.settlement.util.BalanceLedger;
import org.springframework.stereotype.Component;

/**
 * Placeholder for the BYPPAY settlement algorithm.
 */
@Component
public class ByppayStrategy implements SettlementStrategy {

    @Override
    public SettlementResult calculate(BalanceLedger ledger) {
        throw new UnsupportedOperationException("BYPPAY algorithm is not implemented yet");
    }
}

package com.smartsplit.settlement.service.strategy;

import com.smartsplit.settlement.entity.SettlementAlgorithm;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

/**
 * Resolves the appropriate settlement algorithm implementation.
 */
@Component
@RequiredArgsConstructor
public class SettlementStrategyFactory {

    private final MinimumCashFlowStrategy minimumCashFlowStrategy;
    private final ByppayStrategy byppayStrategy;
    private final DirectSettlementStrategy directSettlementStrategy;

    /**
     * Returns the strategy for the requested algorithm.
     *
     * @param algorithm settlement algorithm identifier
     * @return matching strategy implementation
     */
    public SettlementStrategy getStrategy(SettlementAlgorithm algorithm) {
        return switch (algorithm) {
            case MINIMUM_CASH_FLOW -> minimumCashFlowStrategy;
            case BYPPAY -> byppayStrategy;
            case DIRECT -> directSettlementStrategy;
        };
    }
}

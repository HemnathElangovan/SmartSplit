package com.smartsplit.settlement.service.strategy;

import com.smartsplit.settlement.util.BalanceLedger;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThatThrownBy;

/**
 * Unit tests for placeholder settlement strategies.
 */
class PlaceholderStrategyTest {

    private final ByppayStrategy byppayStrategy = new ByppayStrategy();
    private final DirectSettlementStrategy directStrategy = new DirectSettlementStrategy();

    @Test
    void byppayStrategyThrowsUnsupportedOperation() {
        assertThatThrownBy(() -> byppayStrategy.calculate(BalanceLedger.builder().build()))
                .isInstanceOf(UnsupportedOperationException.class)
                .hasMessageContaining("BYPPAY");
    }

    @Test
    void directStrategyThrowsUnsupportedOperation() {
        assertThatThrownBy(() -> directStrategy.calculate(BalanceLedger.builder().build()))
                .isInstanceOf(UnsupportedOperationException.class)
                .hasMessageContaining("DIRECT");
    }
}

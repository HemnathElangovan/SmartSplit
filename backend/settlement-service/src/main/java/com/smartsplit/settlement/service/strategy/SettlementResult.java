package com.smartsplit.settlement.service.strategy;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;

/**
 * Output of a settlement optimization algorithm.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SettlementResult {

    private List<SettlementInstruction> transactions;
    private int beforeTransactionCount;
    private int afterTransactionCount;
    private BigDecimal totalAmount;
    private BigDecimal optimizedAmount;
    private BigDecimal moneySaved;
}

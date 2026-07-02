package com.smartsplit.settlement.service.strategy;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * Internal payment instruction produced by a settlement algorithm.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SettlementInstruction {

    private String payerId;
    private String receiverId;
    private BigDecimal amount;
}

package com.smartsplit.settlement.client.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * Single payment entry applied to expense-service balances on settlement confirmation.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SettlementPaymentClientEntry {

    private String payerId;
    private String receiverId;
    private BigDecimal amount;
}

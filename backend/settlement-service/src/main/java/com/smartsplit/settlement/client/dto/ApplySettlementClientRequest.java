package com.smartsplit.settlement.client.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;

/**
 * Request payload sent to expense-service when confirming a settlement.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ApplySettlementClientRequest {

    private String currency;
    private List<SettlementPaymentClientEntry> payments;
}

package com.smartsplit.settlement.dto.response;

import com.smartsplit.settlement.entity.SettlementAlgorithm;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;

/**
 * Non-persisted preview of optimized settlement instructions.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SettlementPreviewResponse {

    private String groupId;
    private SettlementAlgorithm algorithm;
    private String currency;
    private BigDecimal totalAmount;
    private BigDecimal optimizedAmount;
    private int beforeTransactionCount;
    private int afterTransactionCount;
    private BigDecimal moneySaved;
    private List<SettlementTransactionResponse> transactions;
}

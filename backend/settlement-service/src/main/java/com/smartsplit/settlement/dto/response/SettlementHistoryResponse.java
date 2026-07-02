package com.smartsplit.settlement.dto.response;

import com.smartsplit.settlement.entity.SettlementAlgorithm;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;

/**
 * Historical settlement optimization record for a group.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SettlementHistoryResponse {

    private String id;
    private String groupId;
    private SettlementAlgorithm algorithm;
    private int beforeTransactionCount;
    private int afterTransactionCount;
    private BigDecimal moneySaved;
    private Instant createdAt;
}

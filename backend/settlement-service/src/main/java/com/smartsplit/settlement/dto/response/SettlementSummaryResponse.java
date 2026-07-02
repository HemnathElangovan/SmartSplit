package com.smartsplit.settlement.dto.response;

import com.smartsplit.settlement.entity.SettlementAlgorithm;
import com.smartsplit.settlement.entity.SettlementStatus;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.Instant;

/**
 * Condensed settlement overview for dashboards and list views.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SettlementSummaryResponse {

    private String id;
    private String groupId;
    private SettlementStatus status;
    private BigDecimal totalAmount;
    private BigDecimal optimizedAmount;
    private SettlementAlgorithm algorithmUsed;
    private int transactionCount;
    private Instant createdAt;
}

package com.smartsplit.settlement.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;

/**
 * Aggregated view of active settlements, outstanding balances, and summary metrics.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CurrentSettlementResponse {

    private String groupId;
    private String currency;
    private BigDecimal netBalanceForCurrentUser;
    private List<OutstandingBalanceResponse> outstandingBalances;
    private List<SettlementSummaryResponse> currentSettlements;
    private SettlementSummaryResponse summary;
}

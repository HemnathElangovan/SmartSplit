package com.smartsplit.settlement.client.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;

/**
 * Mirrors the expense-service group balance response for Feign deserialization.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class GroupBalanceClientResponse {

    private String groupId;
    private String currency;
    private BigDecimal netBalanceForCurrentUser;
    private List<GroupBalanceEntryClientResponse> debts;
}

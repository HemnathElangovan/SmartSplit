package com.smartsplit.settlement.client.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.Instant;

/**
 * Mirrors a single group debt entry from expense-service.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class GroupBalanceEntryClientResponse {

    private String debtorId;
    private String creditorId;
    private BigDecimal amount;
    private String currency;
    private Instant updatedAt;
}

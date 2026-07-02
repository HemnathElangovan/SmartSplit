package com.smartsplit.settlement.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;

/**
 * Outstanding balance entry mirrored from the expense service group ledger.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class OutstandingBalanceResponse {

    private String debtorId;
    private String creditorId;
    private BigDecimal amount;
    private String currency;
    private Instant updatedAt;
}

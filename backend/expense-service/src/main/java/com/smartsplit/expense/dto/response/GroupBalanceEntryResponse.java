package com.smartsplit.expense.dto.response;

import lombok.Builder;
import lombok.Data;

import java.math.BigDecimal;
import java.time.Instant;

@Data
@Builder
public class GroupBalanceEntryResponse {

    private String debtorId;
    private String creditorId;
    private BigDecimal amount;
    private String currency;
    private Instant updatedAt;
}

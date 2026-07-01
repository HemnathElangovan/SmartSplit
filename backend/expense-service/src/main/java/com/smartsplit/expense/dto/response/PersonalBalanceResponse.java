package com.smartsplit.expense.dto.response;

import lombok.Builder;
import lombok.Data;

import java.math.BigDecimal;
import java.time.Instant;

@Data
@Builder
public class PersonalBalanceResponse {

    private String userId;
    private BigDecimal totalOwedToMe;
    private BigDecimal totalIOwe;
    private BigDecimal netBalance;
    private String currency;
    private Instant updatedAt;
}

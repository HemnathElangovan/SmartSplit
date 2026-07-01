package com.smartsplit.expense.dto.response;

import lombok.Builder;
import lombok.Data;

import java.math.BigDecimal;
import java.time.Instant;

@Data
@Builder
public class FriendBalanceResponse {

    private String friendUserId;
    private BigDecimal balance;
    private String currency;
    private String direction;
    private Instant updatedAt;
}

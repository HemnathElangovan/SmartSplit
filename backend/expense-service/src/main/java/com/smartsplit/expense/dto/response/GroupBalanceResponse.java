package com.smartsplit.expense.dto.response;

import lombok.Builder;
import lombok.Data;

import java.math.BigDecimal;
import java.util.List;

@Data
@Builder
public class GroupBalanceResponse {

    private String groupId;
    private String currency;
    private BigDecimal netBalanceForCurrentUser;
    private List<GroupBalanceEntryResponse> debts;
}

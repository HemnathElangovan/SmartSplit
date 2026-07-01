package com.smartsplit.expense.dto.response;

import lombok.Builder;
import lombok.Data;

import java.math.BigDecimal;
import java.util.List;

@Data
@Builder
public class ExpenseParticipantResponse {

    private String id;
    private String userId;
    private BigDecimal shareAmount;
    private Integer weight;
    private BigDecimal percentage;
    private List<String> assignedItemIds;
}

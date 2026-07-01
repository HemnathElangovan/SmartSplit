package com.smartsplit.expense.dto.response;

import lombok.Builder;
import lombok.Data;

import java.math.BigDecimal;

@Data
@Builder
public class ExpenseItemResponse {

    private String id;
    private String menuItemId;
    private String name;
    private BigDecimal amount;
    private Integer quantity;
    private BigDecimal lineTotal;
}

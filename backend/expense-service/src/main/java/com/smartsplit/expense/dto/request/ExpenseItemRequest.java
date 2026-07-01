package com.smartsplit.expense.dto.request;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.math.BigDecimal;

@Data
public class ExpenseItemRequest {

    @NotBlank
    private String name;

    private String menuItemId;

    @NotNull
    @DecimalMin("0.01")
    private BigDecimal amount;

    @Min(1)
    private Integer quantity = 1;
}

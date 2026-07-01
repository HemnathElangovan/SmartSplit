package com.smartsplit.expense.dto.request;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import lombok.Data;

import java.math.BigDecimal;
import java.util.List;

@Data
public class ExpenseParticipantRequest {

    @NotBlank
    private String userId;

    @DecimalMin("0.00")
    private BigDecimal shareAmount;

    @Min(1)
    private Integer weight;

    @DecimalMin("0.01")
    @DecimalMax("100.00")
    private BigDecimal percentage;

    private List<String> assignedItemIds;
}

package com.smartsplit.expense.dto.request;

import com.smartsplit.expense.entity.SplitType;
import jakarta.validation.Valid;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@Data
public class CreateExpenseRequest {

    @NotBlank
    private String groupId;

    @NotBlank
    private String shopId;

    @Size(max = 255)
    private String shopName;

    @NotBlank
    private String paidByUserId;

    @NotBlank
    @Size(max = 255)
    private String title;

    @NotNull
    @DecimalMin("0.01")
    private BigDecimal amount;

    @NotBlank
    @Size(min = 3, max = 3)
    private String currency;

    @Size(max = 100)
    private String category;

    private String notes;

    @DecimalMin("0.00")
    private BigDecimal tax;

    @DecimalMin("0.00")
    private BigDecimal discount;

    @DecimalMin("0.00")
    private BigDecimal tip;

    @DecimalMin("0.00")
    private BigDecimal serviceCharge;

    @NotNull
    private SplitType splitType;

    @NotNull
    private LocalDate expenseDate;

    @Valid
    private List<ExpenseItemRequest> items;

    @NotEmpty
    @Valid
    private List<ExpenseParticipantRequest> participants;
}

package com.smartsplit.expense.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * Single payment applied when confirming a group settlement.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SettlementPaymentEntry {

    @NotBlank
    private String payerId;

    @NotBlank
    private String receiverId;

    @NotNull
    @Positive
    private BigDecimal amount;
}

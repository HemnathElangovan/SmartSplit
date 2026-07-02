package com.smartsplit.expense.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

/**
 * Request payload for applying a confirmed group settlement to balances.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ApplySettlementRequest {

    @NotBlank
    private String currency;

    @NotEmpty
    @Valid
    private List<SettlementPaymentEntry> payments;
}

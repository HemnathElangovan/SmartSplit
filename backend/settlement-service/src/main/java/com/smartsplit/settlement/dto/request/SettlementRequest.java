package com.smartsplit.settlement.dto.request;

import com.smartsplit.settlement.entity.PaymentMethod;
import com.smartsplit.settlement.entity.SettlementAlgorithm;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Request payload for creating a persisted group settlement.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SettlementRequest {

    @NotBlank
    private String groupId;

    @NotNull
    private SettlementAlgorithm algorithm;

    private PaymentMethod paymentMethod;
}

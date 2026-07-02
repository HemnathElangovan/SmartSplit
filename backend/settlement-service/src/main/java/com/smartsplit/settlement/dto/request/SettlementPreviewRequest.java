package com.smartsplit.settlement.dto.request;

import com.smartsplit.settlement.entity.SettlementAlgorithm;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Request payload for previewing an optimized settlement without persistence.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SettlementPreviewRequest {

    @NotBlank
    private String groupId;

    @NotNull
    private SettlementAlgorithm algorithm;
}

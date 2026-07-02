package com.smartsplit.settlement.dto.response;

import com.smartsplit.settlement.entity.PaymentMethod;
import com.smartsplit.settlement.entity.SettlementAlgorithm;
import com.smartsplit.settlement.entity.SettlementStatus;
import com.smartsplit.settlement.entity.SettlementTransactionStatus;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;

/**
 * Full settlement details including payment instructions.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SettlementResponse {

    private String id;
    private String groupId;
    private String createdBy;
    private SettlementStatus status;
    private BigDecimal totalAmount;
    private BigDecimal optimizedAmount;
    private SettlementAlgorithm algorithmUsed;
    private Instant createdAt;
    private Instant updatedAt;
    private List<SettlementTransactionResponse> transactions;
}

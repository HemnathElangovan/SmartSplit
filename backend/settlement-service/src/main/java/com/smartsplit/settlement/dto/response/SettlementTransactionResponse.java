package com.smartsplit.settlement.dto.response;

import com.smartsplit.settlement.entity.PaymentMethod;
import com.smartsplit.settlement.entity.SettlementTransactionStatus;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.Instant;

/**
 * Response representation of a single settlement payment instruction.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SettlementTransactionResponse {

    private String id;
    private String payerId;
    private String receiverId;
    private BigDecimal amount;
    private SettlementTransactionStatus status;
    private PaymentMethod paymentMethod;
    private String upiReference;
    private Instant createdAt;
    private Instant completedAt;
}

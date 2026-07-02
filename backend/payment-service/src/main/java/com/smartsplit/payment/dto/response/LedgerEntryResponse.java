package com.smartsplit.payment.dto.response;

import com.smartsplit.payment.entity.LedgerEventType;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.Instant;

/**
 * Response for a ledger financial event.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class LedgerEntryResponse {

    private String id;
    private LedgerEventType eventType;
    private String referenceId;
    private String referenceType;
    private String groupId;
    private String userId;
    private String counterpartyId;
    private BigDecimal amount;
    private String currency;
    private String description;
    private Instant createdAt;
}

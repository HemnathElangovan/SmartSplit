package com.smartsplit.payment.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.Instant;

/**
 * Response for an audit log entry.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AuditLogResponse {

    private String id;
    private String referenceId;
    private String referenceType;
    private BigDecimal beforeBalance;
    private BigDecimal afterBalance;
    private String performedBy;
    private String currency;
    private Instant createdAt;
}

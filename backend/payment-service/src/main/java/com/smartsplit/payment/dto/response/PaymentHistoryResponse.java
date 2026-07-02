package com.smartsplit.payment.dto.response;

import com.smartsplit.payment.entity.PaymentStatus;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.Instant;

/**
 * Response for a payment status transition record.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PaymentHistoryResponse {

    private String id;
    private String paymentId;
    private PaymentStatus fromStatus;
    private PaymentStatus toStatus;
    private String changedBy;
    private String note;
    private Instant createdAt;
}

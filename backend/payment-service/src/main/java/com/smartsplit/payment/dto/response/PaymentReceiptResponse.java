package com.smartsplit.payment.dto.response;

import com.smartsplit.payment.entity.PaymentMethod;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.Instant;

/**
 * Response for an issued payment receipt.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PaymentReceiptResponse {

    private String id;
    private String paymentId;
    private String receiptNumber;
    private String payerId;
    private String receiverId;
    private BigDecimal amount;
    private String currency;
    private PaymentMethod paymentMethod;
    private String settlementId;
    private Instant issuedAt;
}

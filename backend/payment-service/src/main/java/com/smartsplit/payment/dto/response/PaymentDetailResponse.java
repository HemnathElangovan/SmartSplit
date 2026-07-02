package com.smartsplit.payment.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

/**
 * Detailed payment view including history, ledger, audit, and receipt data.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PaymentDetailResponse {

    private PaymentResponse payment;
    private List<PaymentHistoryResponse> history;
    private List<LedgerEntryResponse> ledgerEntries;
    private List<AuditLogResponse> auditLogs;
    private PaymentReceiptResponse receipt;
}

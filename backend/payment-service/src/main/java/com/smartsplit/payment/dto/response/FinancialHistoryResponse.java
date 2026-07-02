package com.smartsplit.payment.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

/**
 * Combined financial history for the authenticated user.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class FinancialHistoryResponse {

    private List<PaymentHistoryResponse> paymentHistory;
    private List<LedgerEntryResponse> ledgerEntries;
}

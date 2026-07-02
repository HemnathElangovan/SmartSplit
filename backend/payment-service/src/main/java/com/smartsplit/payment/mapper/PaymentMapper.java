package com.smartsplit.payment.mapper;

import com.smartsplit.payment.dto.response.AuditLogResponse;
import com.smartsplit.payment.dto.response.LedgerEntryResponse;
import com.smartsplit.payment.dto.response.PaymentDetailResponse;
import com.smartsplit.payment.dto.response.PaymentHistoryResponse;
import com.smartsplit.payment.dto.response.PaymentReceiptResponse;
import com.smartsplit.payment.dto.response.PaymentResponse;
import com.smartsplit.payment.entity.AuditLog;
import com.smartsplit.payment.entity.LedgerEntry;
import com.smartsplit.payment.entity.Payment;
import com.smartsplit.payment.entity.PaymentHistory;
import com.smartsplit.payment.entity.PaymentReceipt;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

import java.util.List;

/**
 * MapStruct mapper for payment entities and DTOs.
 */
@Mapper(componentModel = "spring")
public interface PaymentMapper {

    @Mapping(target = "remainingAmount", expression = "java(payment.getAmount().subtract(payment.getPaidAmount()))")
    @Mapping(target = "gatewayType", expression = "java(payment.getGatewayType() != null ? payment.getGatewayType().name() : null)")
    PaymentResponse toResponse(Payment payment);

    List<PaymentResponse> toResponses(List<Payment> payments);

    PaymentHistoryResponse toHistoryResponse(PaymentHistory history);

    List<PaymentHistoryResponse> toHistoryResponses(List<PaymentHistory> histories);

    LedgerEntryResponse toLedgerResponse(LedgerEntry entry);

    List<LedgerEntryResponse> toLedgerResponses(List<LedgerEntry> entries);

    AuditLogResponse toAuditResponse(AuditLog auditLog);

    List<AuditLogResponse> toAuditResponses(List<AuditLog> auditLogs);

    PaymentReceiptResponse toReceiptResponse(PaymentReceipt receipt);

    default PaymentDetailResponse toDetailResponse(
            Payment payment,
            List<PaymentHistory> history,
            List<LedgerEntry> ledgerEntries,
            List<AuditLog> auditLogs,
            PaymentReceipt receipt) {
        return PaymentDetailResponse.builder()
                .payment(toResponse(payment))
                .history(toHistoryResponses(history))
                .ledgerEntries(toLedgerResponses(ledgerEntries))
                .auditLogs(toAuditResponses(auditLogs))
                .receipt(receipt != null ? toReceiptResponse(receipt) : null)
                .build();
    }
}

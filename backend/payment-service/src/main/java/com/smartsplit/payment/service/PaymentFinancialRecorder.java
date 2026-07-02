package com.smartsplit.payment.service;

import com.smartsplit.payment.entity.AuditLog;
import com.smartsplit.payment.entity.LedgerEntry;
import com.smartsplit.payment.entity.LedgerEventType;
import com.smartsplit.payment.entity.Payment;
import com.smartsplit.payment.entity.PaymentHistory;
import com.smartsplit.payment.entity.PaymentReceipt;
import com.smartsplit.payment.entity.PaymentStatus;
import com.smartsplit.payment.repository.AuditLogRepository;
import com.smartsplit.payment.repository.LedgerEntryRepository;
import com.smartsplit.payment.repository.PaymentHistoryRepository;
import com.smartsplit.payment.repository.PaymentReceiptRepository;
import com.smartsplit.payment.util.PaymentUtils;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.time.Instant;

/**
 * Shared component for recording payment financial events (ledger, audit, receipt).
 */
@Component
@RequiredArgsConstructor
public class PaymentFinancialRecorder {

    private final PaymentHistoryRepository paymentHistoryRepository;
    private final LedgerEntryRepository ledgerEntryRepository;
    private final AuditLogRepository auditLogRepository;
    private final PaymentReceiptRepository paymentReceiptRepository;

    /**
     * Records a payment status transition.
     */
    public void recordHistory(
            Payment payment,
            PaymentStatus fromStatus,
            PaymentStatus toStatus,
            String changedBy,
            String note) {
        paymentHistoryRepository.save(PaymentHistory.builder()
                .paymentId(payment.getId())
                .fromStatus(fromStatus)
                .toStatus(toStatus)
                .changedBy(changedBy)
                .note(note)
                .build());
    }

    /**
     * Records a ledger financial event.
     */
    public void recordLedger(Payment payment, LedgerEventType eventType, String userId, String description) {
        ledgerEntryRepository.save(LedgerEntry.builder()
                .eventType(eventType)
                .referenceId(payment.getId())
                .referenceType("PAYMENT")
                .groupId(payment.getGroupId())
                .userId(userId)
                .counterpartyId(payment.getReceiverId())
                .amount(payment.getAmount())
                .currency(payment.getCurrency())
                .description(description)
                .build());
    }

    /**
     * Records an audit log entry for balance changes.
     */
    public void recordAudit(
            String referenceId,
            String referenceType,
            BigDecimal beforeBalance,
            BigDecimal afterBalance,
            String performedBy,
            String currency) {
        auditLogRepository.save(AuditLog.builder()
                .referenceId(referenceId)
                .referenceType(referenceType)
                .beforeBalance(beforeBalance)
                .afterBalance(afterBalance)
                .performedBy(performedBy)
                .currency(currency)
                .build());
    }

    /**
     * Issues a receipt for a completed payment if one does not already exist.
     */
    public PaymentReceipt issueReceipt(Payment payment) {
        return paymentReceiptRepository.findByPaymentId(payment.getId()).orElseGet(() ->
                paymentReceiptRepository.save(PaymentReceipt.builder()
                        .paymentId(payment.getId())
                        .receiptNumber(PaymentUtils.generateReceiptNumber())
                        .payerId(payment.getPayerId())
                        .receiverId(payment.getReceiverId())
                        .amount(payment.getPaidAmount())
                        .currency(payment.getCurrency())
                        .paymentMethod(payment.getPaymentMethod())
                        .settlementId(payment.getSettlementId())
                        .build()));
    }

    /**
     * Applies a successful full payment completion with ledger, audit, and receipt.
     */
    public void applySuccessfulCompletion(Payment payment, String userId, BigDecimal afterBalance, String note) {
        PaymentStatus previousStatus = payment.getStatus();
        payment.setPaidAmount(payment.getAmount());
        payment.setStatus(PaymentStatus.PAID);
        payment.setCompletedAt(Instant.now());

        recordHistory(payment, previousStatus, PaymentStatus.PAID, userId, note);
        recordLedger(payment, LedgerEventType.PAYMENT_COMPLETED, userId, "Payment completed via gateway");
        if (payment.getSettlementId() != null) {
            recordLedger(payment, LedgerEventType.SETTLEMENT_CONFIRMED, userId, "Settlement payment confirmed");
        }
        issueReceipt(payment);

        BigDecimal beforeBalance = afterBalance != null
                ? PaymentUtils.scale(afterBalance).add(payment.getAmount())
                : BigDecimal.ZERO;
        BigDecimal resolvedAfter = afterBalance != null
                ? PaymentUtils.scale(afterBalance)
                : beforeBalance.subtract(payment.getAmount());
        recordAudit(payment.getId(), "PAYMENT", beforeBalance, resolvedAfter, userId, payment.getCurrency());
    }

    /**
     * Applies a cancelled payment with ledger update.
     */
    public void applyCancellation(Payment payment, String userId, String note) {
        PaymentStatus previousStatus = payment.getStatus();
        payment.setStatus(PaymentStatus.CANCELLED);
        recordHistory(payment, previousStatus, PaymentStatus.CANCELLED, userId, note);
        recordLedger(payment, LedgerEventType.PAYMENT_CANCELLED, userId, "Payment cancelled via gateway");
    }

    /**
     * Applies a failed payment with ledger update.
     */
    public void applyFailure(Payment payment, String userId, String note) {
        PaymentStatus previousStatus = payment.getStatus();
        payment.setStatus(PaymentStatus.FAILED);
        recordHistory(payment, previousStatus, PaymentStatus.FAILED, userId, note);
        recordLedger(payment, LedgerEventType.PAYMENT_FAILED, userId, "Payment failed via gateway");
    }
}

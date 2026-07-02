package com.smartsplit.payment.service;



import com.smartsplit.common.exception.BusinessException;

import com.smartsplit.common.exception.ErrorCode;

import com.smartsplit.payment.dto.request.CancelPaymentRequest;

import com.smartsplit.payment.dto.request.CompletePaymentRequest;

import com.smartsplit.payment.dto.request.CreatePaymentRequest;

import com.smartsplit.payment.dto.response.FinancialHistoryResponse;

import com.smartsplit.payment.dto.response.PaymentDetailResponse;

import com.smartsplit.payment.dto.response.PaymentResponse;

import com.smartsplit.payment.entity.LedgerEventType;

import com.smartsplit.payment.entity.Payment;

import com.smartsplit.payment.entity.PaymentHistory;

import com.smartsplit.payment.entity.PaymentReceipt;

import com.smartsplit.payment.entity.PaymentStatus;

import com.smartsplit.payment.mapper.PaymentMapper;

import com.smartsplit.payment.repository.AuditLogRepository;

import com.smartsplit.payment.repository.LedgerEntryRepository;

import com.smartsplit.payment.repository.PaymentHistoryRepository;

import com.smartsplit.payment.repository.PaymentReceiptRepository;

import com.smartsplit.payment.repository.PaymentRepository;

import com.smartsplit.payment.util.PaymentUtils;

import lombok.RequiredArgsConstructor;

import org.springframework.stereotype.Service;

import org.springframework.transaction.annotation.Transactional;



import java.math.BigDecimal;

import java.time.Instant;

import java.util.List;



/**

 * Core business logic for the financial payment engine.

 */

@Service

@RequiredArgsConstructor

public class PaymentService {



    private final PaymentRepository paymentRepository;

    private final PaymentHistoryRepository paymentHistoryRepository;

    private final LedgerEntryRepository ledgerEntryRepository;

    private final AuditLogRepository auditLogRepository;

    private final PaymentReceiptRepository paymentReceiptRepository;

    private final PaymentFinancialRecorder financialRecorder;

    private final PaymentMapper paymentMapper;



    @Transactional(readOnly = true)

    public List<PaymentResponse> listPayments(String userId, PaymentStatus status) {

        List<Payment> payments = status == null

                ? paymentRepository.findByPayerIdOrReceiverIdOrderByCreatedAtDesc(userId, userId)

                : paymentRepository.findByPayerIdOrReceiverIdAndStatusOrderByCreatedAtDesc(userId, userId, status);

        return paymentMapper.toResponses(payments);

    }



    @Transactional(readOnly = true)

    public FinancialHistoryResponse getFinancialHistory(String userId) {

        return FinancialHistoryResponse.builder()

                .paymentHistory(paymentMapper.toHistoryResponses(

                        paymentHistoryRepository.findByChangedByOrderByCreatedAtDesc(userId)))

                .ledgerEntries(paymentMapper.toLedgerResponses(

                        ledgerEntryRepository.findByUserIdOrderByCreatedAtDesc(userId)))

                .build();

    }



    @Transactional(readOnly = true)

    public PaymentDetailResponse getPayment(String paymentId, String userId) {

        Payment payment = findAccessiblePayment(paymentId, userId);

        return buildDetailResponse(payment);

    }



    @Transactional

    public PaymentResponse createPayment(CreatePaymentRequest request, String userId) {

        BigDecimal amount = PaymentUtils.scale(request.getAmount());

        Payment payment = Payment.builder()

                .payerId(userId)

                .receiverId(request.getReceiverId())

                .amount(amount)

                .paidAmount(BigDecimal.ZERO)

                .currency(request.getCurrency() != null ? request.getCurrency() : "USD")

                .status(PaymentStatus.PENDING)

                .paymentMethod(request.getPaymentMethod())

                .groupId(request.getGroupId())

                .settlementId(request.getSettlementId())

                .settlementTransactionId(request.getSettlementTransactionId())

                .description(request.getDescription())

                .referenceId(request.getReferenceId())

                .referenceType(request.getReferenceType())

                .createdBy(userId)

                .expiresAt(request.getExpiresAt())

                .build();



        Payment saved = paymentRepository.save(payment);

        financialRecorder.recordHistory(saved, null, PaymentStatus.PENDING, userId, "Payment initiated");

        financialRecorder.recordLedger(saved, LedgerEventType.PAYMENT_INITIATED, userId, "Payment initiated");

        if (request.getSettlementId() != null) {

            financialRecorder.recordLedger(saved, LedgerEventType.SETTLEMENT_CREATED, userId, "Settlement payment created");

        }

        financialRecorder.recordAudit(

                saved.getId(),

                "PAYMENT",

                request.getBeforeBalance() != null ? PaymentUtils.scale(request.getBeforeBalance()) : BigDecimal.ZERO,

                request.getBeforeBalance() != null ? PaymentUtils.scale(request.getBeforeBalance()) : BigDecimal.ZERO,

                userId,

                saved.getCurrency());



        return paymentMapper.toResponse(saved);

    }



    @Transactional

    public PaymentResponse completePayment(String paymentId, CompletePaymentRequest request, String userId) {

        Payment payment = findOwnedPayment(paymentId, userId);

        ensureCompletable(payment);



        BigDecimal completionAmount = request.getAmount() != null

                ? PaymentUtils.scale(request.getAmount())

                : payment.getAmount().subtract(payment.getPaidAmount());



        if (completionAmount.compareTo(BigDecimal.ZERO) <= 0) {

            throw new BusinessException(ErrorCode.PAYMENT_CANNOT_COMPLETE);

        }



        BigDecimal newPaidAmount = payment.getPaidAmount().add(completionAmount);

        if (newPaidAmount.compareTo(payment.getAmount()) > 0) {

            throw new BusinessException(ErrorCode.PAYMENT_CANNOT_COMPLETE);

        }



        PaymentStatus previousStatus = payment.getStatus();

        PaymentStatus newStatus = newPaidAmount.compareTo(payment.getAmount()) < 0

                ? PaymentStatus.PARTIAL

                : PaymentStatus.PAID;



        payment.setPaidAmount(newPaidAmount);

        payment.setStatus(newStatus);

        if (newStatus == PaymentStatus.PAID) {

            payment.setCompletedAt(Instant.now());

        }



        Payment saved = paymentRepository.save(payment);

        financialRecorder.recordHistory(saved, previousStatus, newStatus, userId, request.getNote());



        if (newStatus == PaymentStatus.PAID) {

            financialRecorder.recordLedger(saved, LedgerEventType.PAYMENT_COMPLETED, userId, "Payment completed");

            if (saved.getSettlementId() != null) {

                financialRecorder.recordLedger(saved, LedgerEventType.SETTLEMENT_CONFIRMED, userId, "Settlement payment confirmed");

            }

            financialRecorder.issueReceipt(saved);

        }



        BigDecimal beforeBalance = request.getAfterBalance() != null

                ? PaymentUtils.scale(request.getAfterBalance()).add(completionAmount)

                : BigDecimal.ZERO;

        BigDecimal afterBalance = request.getAfterBalance() != null

                ? PaymentUtils.scale(request.getAfterBalance())

                : beforeBalance.subtract(completionAmount);

        financialRecorder.recordAudit(saved.getId(), "PAYMENT", beforeBalance, afterBalance, userId, saved.getCurrency());



        return paymentMapper.toResponse(saved);

    }



    @Transactional

    public PaymentResponse cancelPayment(String paymentId, CancelPaymentRequest request, String userId) {

        Payment payment = findOwnedPayment(paymentId, userId);

        if (payment.getStatus() == PaymentStatus.PAID) {

            throw new BusinessException(ErrorCode.PAYMENT_ALREADY_COMPLETED);

        }

        if (payment.getStatus() == PaymentStatus.CANCELLED) {

            throw new BusinessException(ErrorCode.PAYMENT_ALREADY_CANCELLED);

        }

        if (payment.getStatus() == PaymentStatus.FAILED || payment.getStatus() == PaymentStatus.EXPIRED) {

            throw new BusinessException(ErrorCode.PAYMENT_CANNOT_CANCEL);

        }



        financialRecorder.applyCancellation(payment, userId, request != null ? request.getNote() : null);

        Payment saved = paymentRepository.save(payment);

        return paymentMapper.toResponse(saved);

    }



    private Payment findAccessiblePayment(String paymentId, String userId) {

        Payment payment = paymentRepository.findById(paymentId)

                .orElseThrow(() -> new BusinessException(ErrorCode.PAYMENT_NOT_FOUND));

        if (!payment.getPayerId().equals(userId) && !payment.getReceiverId().equals(userId)) {

            throw new BusinessException(ErrorCode.FORBIDDEN);

        }

        return payment;

    }



    private Payment findOwnedPayment(String paymentId, String userId) {

        return paymentRepository.findByIdAndCreatedBy(paymentId, userId)

                .orElseThrow(() -> new BusinessException(ErrorCode.PAYMENT_NOT_FOUND));

    }



    private void ensureCompletable(Payment payment) {

        if (PaymentUtils.isExpired(payment.getExpiresAt())) {

            payment.setStatus(PaymentStatus.EXPIRED);

            paymentRepository.save(payment);

            throw new BusinessException(ErrorCode.PAYMENT_EXPIRED);

        }

        if (payment.getStatus() == PaymentStatus.PAID) {

            throw new BusinessException(ErrorCode.PAYMENT_ALREADY_COMPLETED);

        }

        if (payment.getStatus() == PaymentStatus.CANCELLED) {

            throw new BusinessException(ErrorCode.PAYMENT_ALREADY_CANCELLED);

        }

        if (payment.getStatus() == PaymentStatus.FAILED || payment.getStatus() == PaymentStatus.EXPIRED) {

            throw new BusinessException(ErrorCode.PAYMENT_CANNOT_COMPLETE);

        }

    }



    private PaymentDetailResponse buildDetailResponse(Payment payment) {

        List<PaymentHistory> history =

                paymentHistoryRepository.findByPaymentIdOrderByCreatedAtDesc(payment.getId());

        var ledgerEntries = ledgerEntryRepository.findByUserIdOrderByCreatedAtDesc(payment.getPayerId())

                .stream()

                .filter(entry -> payment.getId().equals(entry.getReferenceId()))

                .toList();

        var auditLogs = auditLogRepository.findByReferenceIdOrderByCreatedAtDesc(payment.getId());

        PaymentReceipt receipt = paymentReceiptRepository.findByPaymentId(payment.getId()).orElse(null);

        return paymentMapper.toDetailResponse(payment, history, ledgerEntries, auditLogs, receipt);

    }

}


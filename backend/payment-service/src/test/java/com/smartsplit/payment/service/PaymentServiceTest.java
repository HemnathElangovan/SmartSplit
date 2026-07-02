package com.smartsplit.payment.service;

import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.common.exception.ErrorCode;
import com.smartsplit.payment.dto.request.CompletePaymentRequest;
import com.smartsplit.payment.dto.request.CreatePaymentRequest;
import com.smartsplit.payment.dto.response.PaymentResponse;
import com.smartsplit.payment.entity.PaymentMethod;
import com.smartsplit.payment.entity.PaymentStatus;
import com.smartsplit.payment.mapper.PaymentMapper;
import com.smartsplit.payment.mapper.PaymentMapperImpl;
import com.smartsplit.payment.repository.AuditLogRepository;
import com.smartsplit.payment.repository.LedgerEntryRepository;
import com.smartsplit.payment.repository.PaymentHistoryRepository;
import com.smartsplit.payment.repository.PaymentReceiptRepository;
import com.smartsplit.payment.repository.PaymentRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * Unit tests for {@link PaymentService}.
 */
@ExtendWith(MockitoExtension.class)
class PaymentServiceTest {

    @Mock
    private PaymentRepository paymentRepository;

    @Mock
    private PaymentHistoryRepository paymentHistoryRepository;

    @Mock
    private LedgerEntryRepository ledgerEntryRepository;

    @Mock
    private AuditLogRepository auditLogRepository;

    @Mock
    private PaymentReceiptRepository paymentReceiptRepository;

    private PaymentService paymentService;

    @BeforeEach
    void setUp() {
        PaymentMapper mapper = new PaymentMapperImpl();
        PaymentFinancialRecorder recorder = new PaymentFinancialRecorder(
                paymentHistoryRepository,
                ledgerEntryRepository,
                auditLogRepository,
                paymentReceiptRepository);
        paymentService = new PaymentService(
                paymentRepository,
                paymentHistoryRepository,
                ledgerEntryRepository,
                auditLogRepository,
                paymentReceiptRepository,
                recorder,
                mapper);
    }

    @Test
    void createPaymentPersistsPendingPayment() {
        when(paymentRepository.save(any())).thenAnswer(invocation -> {
            var payment = invocation.getArgument(0, com.smartsplit.payment.entity.Payment.class);
            payment.setId("payment-1");
            return payment;
        });

        PaymentResponse response = paymentService.createPayment(
                CreatePaymentRequest.builder()
                        .receiverId("user-2")
                        .amount(new BigDecimal("100.00"))
                        .paymentMethod(PaymentMethod.MANUAL)
                        .build(),
                "user-1");

        assertThat(response.getStatus()).isEqualTo(PaymentStatus.PENDING);
        assertThat(response.getPayerId()).isEqualTo("user-1");
        verify(paymentHistoryRepository).save(any());
        verify(ledgerEntryRepository).save(any());
        verify(auditLogRepository).save(any());
    }

    @Test
    void completePaymentMarksPaidAndIssuesReceipt() {
        var payment = com.smartsplit.payment.entity.Payment.builder()
                .id("payment-1")
                .payerId("user-1")
                .receiverId("user-2")
                .amount(new BigDecimal("50.00"))
                .paidAmount(BigDecimal.ZERO)
                .currency("USD")
                .status(PaymentStatus.PENDING)
                .paymentMethod(PaymentMethod.CASH)
                .createdBy("user-1")
                .build();

        when(paymentRepository.findByIdAndCreatedBy("payment-1", "user-1")).thenReturn(Optional.of(payment));
        when(paymentRepository.save(any())).thenAnswer(invocation -> invocation.getArgument(0));
        when(paymentReceiptRepository.findByPaymentId("payment-1")).thenReturn(Optional.empty());

        PaymentResponse response = paymentService.completePayment(
                "payment-1",
                CompletePaymentRequest.builder().afterBalance(new BigDecimal("0.00")).build(),
                "user-1");

        assertThat(response.getStatus()).isEqualTo(PaymentStatus.PAID);
        verify(paymentReceiptRepository).save(any());
    }

    @Test
    void cancelPaymentMarksCancelled() {
        var payment = com.smartsplit.payment.entity.Payment.builder()
                .id("payment-1")
                .payerId("user-1")
                .receiverId("user-2")
                .amount(new BigDecimal("25.00"))
                .paidAmount(BigDecimal.ZERO)
                .currency("USD")
                .status(PaymentStatus.PENDING)
                .paymentMethod(PaymentMethod.MANUAL)
                .createdBy("user-1")
                .build();

        when(paymentRepository.findByIdAndCreatedBy("payment-1", "user-1")).thenReturn(Optional.of(payment));
        when(paymentRepository.save(any())).thenAnswer(invocation -> invocation.getArgument(0));

        PaymentResponse response = paymentService.cancelPayment("payment-1", null, "user-1");

        assertThat(response.getStatus()).isEqualTo(PaymentStatus.CANCELLED);
        ArgumentCaptor<com.smartsplit.payment.entity.LedgerEntry> captor =
                ArgumentCaptor.forClass(com.smartsplit.payment.entity.LedgerEntry.class);
        verify(ledgerEntryRepository).save(captor.capture());
        assertThat(captor.getValue().getEventType().name()).isEqualTo("PAYMENT_CANCELLED");
    }

    @Test
    void completeAlreadyPaidPaymentFails() {
        var payment = com.smartsplit.payment.entity.Payment.builder()
                .id("payment-1")
                .payerId("user-1")
                .receiverId("user-2")
                .amount(new BigDecimal("50.00"))
                .paidAmount(new BigDecimal("50.00"))
                .currency("USD")
                .status(PaymentStatus.PAID)
                .paymentMethod(PaymentMethod.CASH)
                .createdBy("user-1")
                .build();

        when(paymentRepository.findByIdAndCreatedBy("payment-1", "user-1")).thenReturn(Optional.of(payment));

        assertThatThrownBy(() -> paymentService.completePayment("payment-1", new CompletePaymentRequest(), "user-1"))
                .isInstanceOf(BusinessException.class)
                .extracting("errorCode")
                .isEqualTo(ErrorCode.PAYMENT_ALREADY_COMPLETED);
    }
}

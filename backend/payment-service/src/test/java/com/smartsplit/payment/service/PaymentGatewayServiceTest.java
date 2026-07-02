package com.smartsplit.payment.service;

import com.smartsplit.payment.dto.request.GatewayCallbackRequest;
import com.smartsplit.payment.dto.request.GatewayInitiateRequest;
import com.smartsplit.payment.dto.response.GatewayPaymentResponse;
import com.smartsplit.payment.dto.response.PaymentResponse;
import com.smartsplit.payment.entity.Payment;
import com.smartsplit.payment.entity.PaymentMethod;
import com.smartsplit.payment.entity.PaymentStatus;
import com.smartsplit.payment.gateway.CashGateway;
import com.smartsplit.payment.gateway.GatewayReturnStatus;
import com.smartsplit.payment.gateway.PaymentGatewayFactory;
import com.smartsplit.payment.gateway.PaymentGatewayType;
import com.smartsplit.payment.gateway.RazorpayGateway;
import com.smartsplit.payment.gateway.StripeGateway;
import com.smartsplit.payment.gateway.UpiPaymentGateway;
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
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * Unit tests for {@link PaymentGatewayService}.
 */
@ExtendWith(MockitoExtension.class)
class PaymentGatewayServiceTest {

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

    private PaymentGatewayService paymentGatewayService;

    @BeforeEach
    void setUp() {
        PaymentMapper mapper = new PaymentMapperImpl();
        PaymentFinancialRecorder recorder = new PaymentFinancialRecorder(
                paymentHistoryRepository,
                ledgerEntryRepository,
                auditLogRepository,
                paymentReceiptRepository);
        PaymentGatewayFactory factory = new PaymentGatewayFactory(
                new UpiPaymentGateway(),
                new RazorpayGateway(),
                new StripeGateway(),
                new CashGateway());
        paymentGatewayService = new PaymentGatewayService(
                paymentRepository, factory, recorder, mapper);
    }

    @Test
    void initiateGatewayStoresIntentUriAndTransactionReference() {
        Payment payment = pendingPayment();
        when(paymentRepository.findByIdAndCreatedBy("payment-1", "user-1"))
                .thenReturn(Optional.of(payment));
        when(paymentRepository.save(any(Payment.class))).thenAnswer(invocation -> invocation.getArgument(0));

        GatewayPaymentResponse response = paymentGatewayService.initiateGateway(
                "payment-1",
                GatewayInitiateRequest.builder()
                        .gatewayType(PaymentGatewayType.UPI)
                        .receiverVpa("merchant@upi")
                        .payeeName("Merchant")
                        .build(),
                "user-1");

        assertThat(response.getUpiIntentUri()).startsWith("upi://pay?");
        assertThat(response.getTransactionReference()).isNotBlank();
        assertThat(response.getReturnStatus()).isEqualTo(GatewayReturnStatus.PENDING);
        verify(paymentRepository).save(any(Payment.class));
    }

    @Test
    void successCallbackCompletesPaymentAndIssuesReceipt() {
        Payment payment = pendingPayment();
        payment.setGatewayType(PaymentGatewayType.UPI);
        payment.setTransactionReference("UPI-REF-1");
        when(paymentRepository.findByIdAndCreatedBy("payment-1", "user-1"))
                .thenReturn(Optional.of(payment));
        when(paymentRepository.save(any(Payment.class))).thenAnswer(invocation -> invocation.getArgument(0));
        when(paymentReceiptRepository.findByPaymentId("payment-1")).thenReturn(Optional.empty());
        when(paymentReceiptRepository.save(any())).thenAnswer(invocation -> invocation.getArgument(0));

        PaymentResponse response = paymentGatewayService.handleGatewayCallback(
                "payment-1",
                GatewayCallbackRequest.builder()
                        .gatewayType(PaymentGatewayType.UPI)
                        .returnStatus(GatewayReturnStatus.SUCCESS)
                        .transactionReference("UPI-REF-1")
                        .afterBalance(BigDecimal.ZERO)
                        .build(),
                "user-1");

        assertThat(response.getStatus()).isEqualTo(PaymentStatus.PAID);
        verify(paymentReceiptRepository).save(any());
        verify(ledgerEntryRepository).save(any());
        verify(auditLogRepository).save(any());
    }

    private Payment pendingPayment() {
        return Payment.builder()
                .id("payment-1")
                .payerId("user-1")
                .receiverId("user-2")
                .amount(new BigDecimal("50.00"))
                .paidAmount(BigDecimal.ZERO)
                .currency("INR")
                .status(PaymentStatus.PENDING)
                .paymentMethod(PaymentMethod.MANUAL)
                .createdBy("user-1")
                .build();
    }
}

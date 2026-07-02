package com.smartsplit.payment.repository;

import com.smartsplit.payment.entity.Payment;
import com.smartsplit.payment.entity.PaymentMethod;
import com.smartsplit.payment.entity.PaymentStatus;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.orm.jpa.DataJpaTest;
import org.springframework.test.context.ActiveProfiles;

import java.math.BigDecimal;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * Repository tests for payment persistence.
 */
@DataJpaTest
@ActiveProfiles("test")
class PaymentRepositoryTest {

    @Autowired
    private PaymentRepository paymentRepository;

    @Test
    void savesAndFindsPayment() {
        Payment payment = Payment.builder()
                .payerId("user-1")
                .receiverId("user-2")
                .amount(new BigDecimal("75.00"))
                .paidAmount(BigDecimal.ZERO)
                .currency("USD")
                .status(PaymentStatus.PENDING)
                .paymentMethod(PaymentMethod.MANUAL)
                .createdBy("user-1")
                .build();

        Payment saved = paymentRepository.save(payment);

        assertThat(saved.getId()).isNotNull();
        assertThat(paymentRepository.findByPayerIdOrReceiverIdOrderByCreatedAtDesc("user-1", "user-1"))
                .hasSize(1);
    }
}

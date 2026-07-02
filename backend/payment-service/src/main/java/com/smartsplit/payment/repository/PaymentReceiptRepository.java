package com.smartsplit.payment.repository;

import com.smartsplit.payment.entity.PaymentReceipt;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

/**
 * Persistence layer for {@link PaymentReceipt} entities.
 */
public interface PaymentReceiptRepository extends JpaRepository<PaymentReceipt, String> {

    Optional<PaymentReceipt> findByPaymentId(String paymentId);

    Optional<PaymentReceipt> findByReceiptNumber(String receiptNumber);
}

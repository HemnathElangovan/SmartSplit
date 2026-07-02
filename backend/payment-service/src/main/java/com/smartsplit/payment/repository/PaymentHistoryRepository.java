package com.smartsplit.payment.repository;

import com.smartsplit.payment.entity.PaymentHistory;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

/**
 * Persistence layer for {@link PaymentHistory} entities.
 */
public interface PaymentHistoryRepository extends JpaRepository<PaymentHistory, String> {

    List<PaymentHistory> findByPaymentIdOrderByCreatedAtDesc(String paymentId);

    List<PaymentHistory> findByChangedByOrderByCreatedAtDesc(String changedBy);
}

package com.smartsplit.payment.repository;

import com.smartsplit.payment.entity.Payment;
import com.smartsplit.payment.entity.PaymentStatus;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

/**
 * Persistence layer for {@link Payment} entities.
 */
public interface PaymentRepository extends JpaRepository<Payment, String> {

    List<Payment> findByPayerIdOrReceiverIdOrderByCreatedAtDesc(String payerId, String receiverId);

    List<Payment> findByPayerIdOrReceiverIdAndStatusOrderByCreatedAtDesc(
            String payerId, String receiverId, PaymentStatus status);

    Optional<Payment> findByIdAndCreatedBy(String id, String createdBy);

    boolean existsByPayerIdOrReceiverId(String payerId, String receiverId);
}

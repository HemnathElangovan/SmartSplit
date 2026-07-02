package com.smartsplit.payment.repository;

import com.smartsplit.payment.entity.AuditLog;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

/**
 * Persistence layer for {@link AuditLog} entities.
 */
public interface AuditLogRepository extends JpaRepository<AuditLog, String> {

    List<AuditLog> findByReferenceIdOrderByCreatedAtDesc(String referenceId);

    List<AuditLog> findByPerformedByOrderByCreatedAtDesc(String performedBy);
}

package com.smartsplit.payment.repository;

import com.smartsplit.payment.entity.LedgerEntry;
import com.smartsplit.payment.entity.LedgerEventType;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

/**
 * Persistence layer for {@link LedgerEntry} entities.
 */
public interface LedgerEntryRepository extends JpaRepository<LedgerEntry, String> {

    List<LedgerEntry> findByUserIdOrderByCreatedAtDesc(String userId);

    List<LedgerEntry> findByUserIdAndEventTypeOrderByCreatedAtDesc(String userId, LedgerEventType eventType);
}

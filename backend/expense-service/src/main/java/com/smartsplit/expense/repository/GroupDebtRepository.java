package com.smartsplit.expense.repository;

import com.smartsplit.expense.entity.GroupDebt;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface GroupDebtRepository extends JpaRepository<GroupDebt, String> {

    Optional<GroupDebt> findByGroupIdAndDebtorIdAndCreditorId(
            String groupId, String debtorId, String creditorId);

    List<GroupDebt> findByGroupId(String groupId);

    List<GroupDebt> findByGroupIdAndDebtorId(String groupId, String debtorId);

    List<GroupDebt> findByGroupIdAndCreditorId(String groupId, String creditorId);
}

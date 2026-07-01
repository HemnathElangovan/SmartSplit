package com.smartsplit.expense.repository;

import com.smartsplit.expense.entity.PersonalBalance;
import org.springframework.data.jpa.repository.JpaRepository;

public interface PersonalBalanceRepository extends JpaRepository<PersonalBalance, String> {
}

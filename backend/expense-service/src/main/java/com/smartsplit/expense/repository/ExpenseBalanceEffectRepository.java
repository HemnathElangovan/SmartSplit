package com.smartsplit.expense.repository;

import com.smartsplit.expense.entity.ExpenseBalanceEffect;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ExpenseBalanceEffectRepository extends JpaRepository<ExpenseBalanceEffect, String> {

    List<ExpenseBalanceEffect> findByExpenseId(String expenseId);

    void deleteByExpenseId(String expenseId);
}

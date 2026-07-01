package com.smartsplit.expense.service;

import com.smartsplit.expense.entity.Expense;
import com.smartsplit.expense.entity.ExpenseParticipant;
import com.smartsplit.expense.entity.SplitType;
import com.smartsplit.expense.repository.ExpenseBalanceEffectRepository;
import com.smartsplit.expense.repository.FriendBalanceRepository;
import com.smartsplit.expense.repository.GroupDebtRepository;
import com.smartsplit.expense.repository.PersonalBalanceRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@ActiveProfiles("test")
class BalanceServiceTest {

    @Autowired
    private BalanceService balanceService;

    @Autowired
    private ExpenseBalanceEffectRepository balanceEffectRepository;

    @Autowired
    private GroupDebtRepository groupDebtRepository;

    @Autowired
    private FriendBalanceRepository friendBalanceRepository;

    @Autowired
    private PersonalBalanceRepository personalBalanceRepository;

    @BeforeEach
    void clean() {
        balanceEffectRepository.deleteAll();
        groupDebtRepository.deleteAll();
        friendBalanceRepository.deleteAll();
        personalBalanceRepository.deleteAll();
    }

    @Test
    void applyAndReverseExpenseBalances() {
        Expense expense = Expense.builder()
                .id(UUID.randomUUID().toString())
                .groupId("group-1")
                .shopId("shop-1")
                .paidByUserId("user-1")
                .createdByUserId("user-1")
                .title("Lunch")
                .amount(new BigDecimal("100.00"))
                .currency("USD")
                .splitType(SplitType.EQUAL)
                .expenseDate(LocalDate.now())
                .build();

        ExpenseParticipant payer = ExpenseParticipant.builder()
                .userId("user-1")
                .shareAmount(new BigDecimal("50.00"))
                .build();
        ExpenseParticipant friend = ExpenseParticipant.builder()
                .userId("user-2")
                .shareAmount(new BigDecimal("50.00"))
                .build();
        expense.setParticipants(List.of(payer, friend));

        balanceService.applyExpenseBalances(expense);

        var personal = balanceService.getPersonalBalance("user-1");
        assertThat(personal.getTotalOwedToMe()).isEqualByComparingTo("50.00");

        var friendBalance = balanceService.getFriendBalance("user-1", "user-2");
        assertThat(friendBalance.getDirection()).isEqualTo("OWED_TO_ME");
        assertThat(friendBalance.getBalance()).isEqualByComparingTo("50.00");

        balanceService.reverseExpenseBalances(expense.getId());
        var cleared = balanceService.getPersonalBalance("user-1");
        assertThat(cleared.getTotalOwedToMe()).isEqualByComparingTo("0.00");
    }
}

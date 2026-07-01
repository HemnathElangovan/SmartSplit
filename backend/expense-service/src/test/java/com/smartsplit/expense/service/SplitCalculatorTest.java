package com.smartsplit.expense.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.smartsplit.expense.dto.request.ExpenseParticipantRequest;
import com.smartsplit.expense.entity.Expense;
import com.smartsplit.expense.entity.ExpenseItem;
import com.smartsplit.expense.entity.ExpenseParticipant;
import com.smartsplit.expense.entity.SplitType;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

class SplitCalculatorTest {

    private SplitCalculator splitCalculator;

    @BeforeEach
    void setUp() {
        splitCalculator = new SplitCalculator(new ObjectMapper());
    }

    @Test
    void equalSplit_shouldDivideNetAmountEvenly() {
        Expense expense = baseExpense(SplitType.EQUAL, "100.00", "10.00", "5.00");
        ExpenseParticipant p1 = participant(expense, "user-1");
        ExpenseParticipant p2 = participant(expense, "user-2");
        expense.getParticipants().addAll(List.of(p1, p2));

        splitCalculator.calculateAndApply(expense, List.of(request("user-1"), request("user-2")));

        assertThat(p1.getShareAmount()).isEqualByComparingTo("52.50");
        assertThat(p2.getShareAmount()).isEqualByComparingTo("52.50");
    }

    @Test
    void percentageSplit_shouldApplyPercentages() {
        Expense expense = baseExpense(SplitType.PERCENTAGE, "100.00", "0.00", "0.00");
        ExpenseParticipant p1 = participant(expense, "user-1");
        ExpenseParticipant p2 = participant(expense, "user-2");
        expense.getParticipants().addAll(List.of(p1, p2));

        ExpenseParticipantRequest r1 = request("user-1");
        r1.setPercentage(new BigDecimal("60"));
        ExpenseParticipantRequest r2 = request("user-2");
        r2.setPercentage(new BigDecimal("40"));

        splitCalculator.calculateAndApply(expense, List.of(r1, r2));

        assertThat(p1.getShareAmount()).isEqualByComparingTo("60.00");
        assertThat(p2.getShareAmount()).isEqualByComparingTo("40.00");
    }

    @Test
    void weightedSplit_shouldApplyWeights() {
        Expense expense = baseExpense(SplitType.WEIGHTED, "100.00", "0.00", "0.00");
        ExpenseParticipant p1 = participant(expense, "user-1");
        ExpenseParticipant p2 = participant(expense, "user-2");
        expense.getParticipants().addAll(List.of(p1, p2));

        ExpenseParticipantRequest r1 = request("user-1");
        r1.setWeight(1);
        ExpenseParticipantRequest r2 = request("user-2");
        r2.setWeight(3);

        splitCalculator.calculateAndApply(expense, List.of(r1, r2));

        assertThat(p1.getShareAmount()).isEqualByComparingTo("25.00");
        assertThat(p2.getShareAmount()).isEqualByComparingTo("75.00");
    }

    @Test
    void customSplit_shouldUseProvidedShares() {
        Expense expense = baseExpense(SplitType.CUSTOM, "100.00", "0.00", "0.00");
        ExpenseParticipant p1 = participant(expense, "user-1");
        ExpenseParticipant p2 = participant(expense, "user-2");
        expense.getParticipants().addAll(List.of(p1, p2));

        ExpenseParticipantRequest r1 = request("user-1");
        r1.setShareAmount(new BigDecimal("30.00"));
        ExpenseParticipantRequest r2 = request("user-2");
        r2.setShareAmount(new BigDecimal("70.00"));

        splitCalculator.calculateAndApply(expense, List.of(r1, r2));

        assertThat(p1.getShareAmount()).isEqualByComparingTo("30.00");
        assertThat(p2.getShareAmount()).isEqualByComparingTo("70.00");
    }

    @Test
    void itemWiseSplit_shouldSumAssignedItems() {
        Expense expense = baseExpense(SplitType.ITEM_WISE, "0.00", "0.00", "0.00");
        ExpenseItem pizza = ExpenseItem.builder()
                .id("item-1")
                .expense(expense)
                .name("Pizza")
                .amount(new BigDecimal("20.00"))
                .quantity(1)
                .build();
        ExpenseItem drinks = ExpenseItem.builder()
                .id("item-2")
                .expense(expense)
                .name("Drinks")
                .amount(new BigDecimal("10.00"))
                .quantity(2)
                .build();
        expense.getItems().addAll(List.of(pizza, drinks));
        expense.setAmount(new BigDecimal("40.00"));

        ExpenseParticipant p1 = participant(expense, "user-1");
        ExpenseParticipant p2 = participant(expense, "user-2");
        expense.getParticipants().addAll(List.of(p1, p2));

        ExpenseParticipantRequest r1 = request("user-1");
        r1.setAssignedItemIds(List.of("item-1"));
        ExpenseParticipantRequest r2 = request("user-2");
        r2.setAssignedItemIds(List.of("item-2"));

        splitCalculator.calculateAndApply(expense, List.of(r1, r2));

        assertThat(p1.getShareAmount()).isEqualByComparingTo("20.00");
        assertThat(p2.getShareAmount()).isEqualByComparingTo("20.00");
    }

    private Expense baseExpense(SplitType splitType, String amount, String tax, String discount) {
        return Expense.builder()
                .splitType(splitType)
                .amount(new BigDecimal(amount))
                .tax(new BigDecimal(tax))
                .discount(new BigDecimal(discount))
                .build();
    }

    private ExpenseParticipant participant(Expense expense, String userId) {
        return ExpenseParticipant.builder().expense(expense).userId(userId).build();
    }

    private ExpenseParticipantRequest request(String userId) {
        ExpenseParticipantRequest request = new ExpenseParticipantRequest();
        request.setUserId(userId);
        return request;
    }
}

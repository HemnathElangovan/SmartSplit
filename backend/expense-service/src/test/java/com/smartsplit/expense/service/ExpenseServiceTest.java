package com.smartsplit.expense.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.smartsplit.expense.dto.request.CreateExpenseRequest;
import com.smartsplit.expense.dto.request.ExpenseParticipantRequest;
import com.smartsplit.expense.entity.Expense;
import com.smartsplit.expense.entity.SplitType;
import com.smartsplit.expense.mapper.AssignedItemIdsConverter;
import com.smartsplit.expense.mapper.ExpenseEntityFactory;
import com.smartsplit.expense.mapper.ExpenseMapperImpl;
import com.smartsplit.expense.repository.ExpenseRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;

import org.springframework.test.util.ReflectionTestUtils;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class ExpenseServiceTest {

    @Mock
    private ExpenseRepository expenseRepository;

    @Mock
    private BillCalculatorService billCalculatorService;

    @Mock
    private BalanceService balanceService;

    @Mock
    private ParticipantResolutionService participantResolutionService;

    private ExpenseService expenseService;

    @BeforeEach
    void setUp() {
        ExpenseEntityFactory expenseEntityFactory =
                new ExpenseEntityFactory(new AssignedItemIdsConverter(new ObjectMapper()));
        ExpenseMapperImpl expenseMapper = new ExpenseMapperImpl();
        ReflectionTestUtils.setField(
                expenseMapper,
                "assignedItemIdsConverter",
                new AssignedItemIdsConverter(new ObjectMapper()));
        expenseService = new ExpenseService(
                expenseRepository,
                expenseMapper,
                expenseEntityFactory,
                new SplitCalculator(new ObjectMapper()),
                billCalculatorService,
                balanceService,
                participantResolutionService);
        when(participantResolutionService.resolveParticipants(anyString(), anyList()))
                .thenAnswer(invocation -> invocation.getArgument(1));
        SecurityContextHolder.getContext().setAuthentication(
                new UsernamePasswordAuthenticationToken("user-1", null));
    }

    @Test
    void create_shouldPersistEqualSplitExpense() {
        CreateExpenseRequest request = new CreateExpenseRequest();
        request.setGroupId("group-1");
        request.setShopId("shop-1");
        request.setShopName("Test Cafe");
        request.setPaidByUserId("user-1");
        request.setTitle("Dinner");
        request.setAmount(new BigDecimal("100.00"));
        request.setCurrency("USD");
        request.setCategory("food");
        request.setSplitType(SplitType.EQUAL);
        request.setExpenseDate(LocalDate.now());

        ExpenseParticipantRequest p1 = new ExpenseParticipantRequest();
        p1.setUserId("user-1");
        ExpenseParticipantRequest p2 = new ExpenseParticipantRequest();
        p2.setUserId("user-2");
        request.setParticipants(List.of(p1, p2));

        when(expenseRepository.save(any())).thenAnswer(inv -> {
            Expense expense = inv.getArgument(0, Expense.class);
            expense.setId("expense-1");
            return expense;
        });
        org.mockito.Mockito.doAnswer(inv -> {
            Expense expense = inv.getArgument(0, Expense.class);
            if (expense.getItems() != null && !expense.getItems().isEmpty()) {
                expense.setAmount(expense.getSubtotal());
            }
            return null;
        }).when(billCalculatorService).normalizeAmountFromItems(any());

        var response = expenseService.create(request);

        assertThat(response.getId()).isEqualTo("expense-1");
        assertThat(response.getParticipants()).hasSize(2);
        assertThat(response.getParticipants().get(0).getShareAmount()).isEqualByComparingTo("50.00");
        assertThat(response.getParticipants().get(1).getShareAmount()).isEqualByComparingTo("50.00");
    }
}

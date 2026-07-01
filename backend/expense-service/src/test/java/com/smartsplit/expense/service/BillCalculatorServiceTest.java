package com.smartsplit.expense.service;

import com.smartsplit.expense.dto.request.CalculateBillRequest;
import com.smartsplit.expense.dto.request.ExpenseItemRequest;
import com.smartsplit.expense.dto.request.ExpenseParticipantRequest;
import com.smartsplit.expense.entity.SplitType;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@ActiveProfiles("test")
class BillCalculatorServiceTest {

    @Autowired
    private BillCalculatorService billCalculatorService;

    @Test
    void calculate_shouldIncludeTaxTipServiceChargeAndDiscount() {
        CalculateBillRequest request = new CalculateBillRequest();
        request.setGroupId("group-1");
        request.setShopId("shop-1");
        request.setShopName("Test Cafe");
        request.setPaidByUserId("user-1");
        request.setTitle("Dinner");
        request.setCurrency("USD");
        request.setSplitType(SplitType.EQUAL);
        request.setExpenseDate(LocalDate.now());
        request.setTax(new BigDecimal("10.00"));
        request.setDiscount(new BigDecimal("5.00"));
        request.setTip(new BigDecimal("8.00"));
        request.setServiceCharge(new BigDecimal("4.00"));

        ExpenseItemRequest item = new ExpenseItemRequest();
        item.setName("Pasta");
        item.setAmount(new BigDecimal("40.00"));
        item.setQuantity(2);
        request.setItems(List.of(item));

        ExpenseParticipantRequest p1 = new ExpenseParticipantRequest();
        p1.setUserId("user-1");
        ExpenseParticipantRequest p2 = new ExpenseParticipantRequest();
        p2.setUserId("user-2");
        request.setParticipants(List.of(p1, p2));

        var result = billCalculatorService.calculate(request);

        assertThat(result.getSubtotal()).isEqualByComparingTo("80.00");
        assertThat(result.getGrandTotal()).isEqualByComparingTo("97.00");
        assertThat(result.getParticipantShares()).hasSize(2);
        assertThat(result.getParticipantShares().get(0).getShareAmount())
                .isEqualByComparingTo("48.50");
    }
}

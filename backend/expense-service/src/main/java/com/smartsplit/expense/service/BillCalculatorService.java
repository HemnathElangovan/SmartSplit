package com.smartsplit.expense.service;

import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.common.exception.ErrorCode;
import com.smartsplit.expense.dto.request.CalculateBillRequest;
import com.smartsplit.expense.dto.request.ExpenseItemRequest;
import com.smartsplit.expense.dto.response.BillCalculationResponse;
import com.smartsplit.expense.dto.response.ParticipantShareResponse;
import com.smartsplit.expense.entity.Expense;
import com.smartsplit.expense.entity.ExpenseItem;
import com.smartsplit.expense.entity.ExpenseParticipant;
import com.smartsplit.expense.entity.SplitType;
import com.smartsplit.expense.mapper.ExpenseEntityFactory;
import com.smartsplit.expense.mapper.ExpenseMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class BillCalculatorService {

    private final ExpenseMapper expenseMapper;
    private final ExpenseEntityFactory expenseEntityFactory;
    private final SplitCalculator splitCalculator;

    public BillCalculationResponse calculate(CalculateBillRequest request) {
        Expense expense = expenseMapper.toEntity(toCreateRequest(request));
        expense.setShopId(request.getShopId());
        expense.setShopName(request.getShopName());
        expense.setTip(request.getTip());
        expense.setServiceCharge(request.getServiceCharge());
        applyDraftChildren(expense, request);

        if (expense.getSplitType() == SplitType.ITEM_WISE && expense.getItems().isEmpty()) {
            throw new BusinessException(ErrorCode.VALIDATION_ERROR, "Item-wise split requires expense items");
        }

        persistItemsForResolution(expense);
        splitCalculator.calculateAndApply(expense, request.getParticipants());
        if (expense.getSplitType() != SplitType.ITEM_WISE) {
            splitCalculator.resolveAssignedItemIds(expense, request.getParticipants());
        }

        List<ParticipantShareResponse> shares = expense.getParticipants().stream()
                .map(participant -> ParticipantShareResponse.builder()
                        .userId(participant.getUserId())
                        .shareAmount(participant.getShareAmount())
                        .weight(participant.getWeight())
                        .percentage(participant.getPercentage())
                        .assignedItemIds(splitCalculator.readAssignedItemIds(participant.getAssignedItemIds()))
                        .build())
                .toList();

        return BillCalculationResponse.builder()
                .subtotal(expense.getSubtotal())
                .tax(expense.getTax())
                .discount(expense.getDiscount())
                .serviceCharge(expense.getServiceCharge())
                .tip(expense.getTip())
                .grandTotal(expense.getGrandTotal())
                .currency(expense.getCurrency())
                .splitType(expense.getSplitType())
                .participantShares(shares)
                .build();
    }

    public void normalizeAmountFromItems(Expense expense) {
        if (expense.getItems() != null && !expense.getItems().isEmpty()) {
            expense.setAmount(expense.getSubtotal());
        }
    }

    private void applyDraftChildren(Expense expense, CalculateBillRequest request) {
        expense.getItems().clear();
        expense.getParticipants().clear();
        if (request.getItems() != null) {
            for (ExpenseItemRequest itemRequest : request.getItems()) {
                expense.getItems().add(expenseEntityFactory.toItemEntity(itemRequest, expense));
            }
        }
        request.getParticipants().forEach(participantRequest ->
                expense.getParticipants().add(
                        expenseEntityFactory.toParticipantEntity(participantRequest, expense)));
    }

    private void persistItemsForResolution(Expense expense) {
        if (expense.getSplitType() != SplitType.ITEM_WISE) {
            return;
        }
        for (ExpenseItem item : expense.getItems()) {
            if (item.getId() == null) {
                item.setId(UUID.randomUUID().toString());
            }
            if (item.getQuantity() == null) {
                item.setQuantity(1);
            }
        }
    }

    private com.smartsplit.expense.dto.request.CreateExpenseRequest toCreateRequest(CalculateBillRequest request) {
        com.smartsplit.expense.dto.request.CreateExpenseRequest create =
                new com.smartsplit.expense.dto.request.CreateExpenseRequest();
        create.setGroupId(request.getGroupId());
        create.setShopId(request.getShopId());
        create.setShopName(request.getShopName());
        create.setPaidByUserId(request.getPaidByUserId());
        create.setTitle(request.getTitle());
        create.setAmount(request.getAmount() != null ? request.getAmount() : BigDecimal.ZERO);
        create.setCurrency(request.getCurrency());
        create.setCategory(request.getCategory());
        create.setNotes(request.getNotes());
        create.setTax(request.getTax());
        create.setDiscount(request.getDiscount());
        create.setTip(request.getTip());
        create.setServiceCharge(request.getServiceCharge());
        create.setSplitType(request.getSplitType());
        create.setExpenseDate(request.getExpenseDate());
        create.setItems(request.getItems());
        create.setParticipants(request.getParticipants());
        return create;
    }
}

package com.smartsplit.expense.mapper;

import com.smartsplit.expense.dto.request.ExpenseItemRequest;
import com.smartsplit.expense.dto.request.ExpenseParticipantRequest;
import com.smartsplit.expense.entity.Expense;
import com.smartsplit.expense.entity.ExpenseItem;
import com.smartsplit.expense.entity.ExpenseParticipant;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
public class ExpenseEntityFactory {

    private final AssignedItemIdsConverter assignedItemIdsConverter;

    public ExpenseItem toItemEntity(ExpenseItemRequest request, Expense expense) {
        ExpenseItem item = new ExpenseItem();
        item.setExpense(expense);
        item.setMenuItemId(request.getMenuItemId());
        item.setName(request.getName());
        item.setAmount(request.getAmount());
        item.setQuantity(request.getQuantity() != null ? request.getQuantity() : 1);
        return item;
    }

    public ExpenseParticipant toParticipantEntity(ExpenseParticipantRequest request, Expense expense) {
        ExpenseParticipant participant = new ExpenseParticipant();
        participant.setExpense(expense);
        participant.setUserId(request.getUserId());
        participant.setShareAmount(request.getShareAmount());
        participant.setWeight(request.getWeight());
        participant.setPercentage(request.getPercentage());
        participant.setAssignedItemIds(assignedItemIdsConverter.toJson(request.getAssignedItemIds()));
        return participant;
    }
}

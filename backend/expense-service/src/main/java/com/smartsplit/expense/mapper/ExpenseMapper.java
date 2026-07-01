package com.smartsplit.expense.mapper;

import com.smartsplit.expense.dto.request.CreateExpenseRequest;
import com.smartsplit.expense.dto.request.UpdateExpenseRequest;
import com.smartsplit.expense.dto.response.ExpenseAttachmentResponse;
import com.smartsplit.expense.dto.response.ExpenseItemResponse;
import com.smartsplit.expense.dto.response.ExpenseParticipantResponse;
import com.smartsplit.expense.dto.response.ExpenseResponse;
import com.smartsplit.expense.entity.Expense;
import com.smartsplit.expense.entity.ExpenseAttachment;
import com.smartsplit.expense.entity.ExpenseItem;
import com.smartsplit.expense.entity.ExpenseParticipant;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;

@Mapper(componentModel = "spring", uses = AssignedItemIdsConverter.class)
public interface ExpenseMapper {

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "createdByUserId", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    @Mapping(target = "items", ignore = true)
    @Mapping(target = "participants", ignore = true)
    @Mapping(target = "attachments", ignore = true)
    Expense toEntity(CreateExpenseRequest request);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "groupId", ignore = true)
    @Mapping(target = "createdByUserId", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    @Mapping(target = "items", ignore = true)
    @Mapping(target = "participants", ignore = true)
    @Mapping(target = "attachments", ignore = true)
    void updateEntity(UpdateExpenseRequest request, @MappingTarget Expense expense);

    @Mapping(target = "netAmount", expression = "java(expense.getNetAmount())")
    @Mapping(target = "subtotal", expression = "java(expense.getSubtotal())")
    @Mapping(target = "grandTotal", expression = "java(expense.getGrandTotal())")
    ExpenseResponse toResponse(Expense expense);

    @Mapping(target = "lineTotal", expression = "java(item.getLineTotal())")
    ExpenseItemResponse toItemResponse(ExpenseItem item);

    @Mapping(target = "assignedItemIds", source = "assignedItemIds")
    ExpenseParticipantResponse toParticipantResponse(ExpenseParticipant participant);

    ExpenseAttachmentResponse toAttachmentResponse(ExpenseAttachment attachment);
}

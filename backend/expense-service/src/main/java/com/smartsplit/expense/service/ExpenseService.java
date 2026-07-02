package com.smartsplit.expense.service;

import com.smartsplit.common.dto.PageResponse;
import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.common.exception.ErrorCode;
import com.smartsplit.common.security.SecurityUtils;
import com.smartsplit.expense.dto.request.AddAttachmentRequest;
import com.smartsplit.expense.dto.request.CalculateBillRequest;
import com.smartsplit.expense.dto.request.CreateExpenseRequest;
import com.smartsplit.expense.dto.request.ExpenseItemRequest;
import com.smartsplit.expense.dto.request.ExpenseParticipantRequest;
import com.smartsplit.expense.dto.request.UpdateExpenseRequest;
import com.smartsplit.expense.dto.response.BillCalculationResponse;
import com.smartsplit.expense.dto.response.ExpenseAttachmentResponse;
import com.smartsplit.expense.dto.response.ExpenseResponse;
import com.smartsplit.expense.dto.response.ExpenseTimelineEntryResponse;
import com.smartsplit.expense.entity.Expense;
import com.smartsplit.expense.entity.ExpenseAttachment;
import com.smartsplit.expense.entity.ExpenseItem;
import com.smartsplit.expense.entity.ExpenseParticipant;
import com.smartsplit.expense.entity.SplitType;
import com.smartsplit.expense.mapper.ExpenseEntityFactory;
import com.smartsplit.expense.mapper.ExpenseMapper;
import com.smartsplit.expense.repository.ExpenseRepository;
import com.smartsplit.expense.repository.ExpenseSpecifications;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class ExpenseService {

    private final ExpenseRepository expenseRepository;
    private final ExpenseMapper expenseMapper;
    private final ExpenseEntityFactory expenseEntityFactory;
    private final SplitCalculator splitCalculator;
    private final BillCalculatorService billCalculatorService;
    private final BalanceService balanceService;
    private final ParticipantResolutionService participantResolutionService;

    @Transactional
    public BillCalculationResponse calculateBill(CalculateBillRequest request) {
        List<ExpenseParticipantRequest> participants = participantResolutionService.resolveParticipants(
                request.getGroupId(), request.getParticipants());
        request.setParticipants(participants);
        validateParticipantAccess(participants, SecurityUtils.getCurrentUserId(), request.getPaidByUserId());
        return billCalculatorService.calculate(request);
    }

    @Transactional
    public ExpenseResponse create(CreateExpenseRequest request) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        validateRestaurantVisit(request.getShopId());
        List<ExpenseParticipantRequest> participants = participantResolutionService.resolveParticipants(
                request.getGroupId(), request.getParticipants());
        request.setParticipants(participants);
        validateParticipantAccess(participants, currentUserId, request.getPaidByUserId());

        Expense expense = expenseMapper.toEntity(request);
        expense.setCreatedByUserId(currentUserId);
        applyChildren(expense, request.getItems(), participants);
        billCalculatorService.normalizeAmountFromItems(expense);

        if (expense.getSplitType() == SplitType.ITEM_WISE && expense.getItems().isEmpty()) {
            throw new BusinessException(ErrorCode.VALIDATION_ERROR, "Item-wise split requires expense items");
        }

        persistItemsForResolution(expense);
        splitCalculator.calculateAndApply(expense, participants);
        if (expense.getSplitType() != SplitType.ITEM_WISE) {
            splitCalculator.resolveAssignedItemIds(expense, participants);
        }

        Expense saved = expenseRepository.save(expense);
        balanceService.applyExpenseBalances(saved);
        return expenseMapper.toResponse(saved);
    }

    @Transactional
    public ExpenseResponse update(String id, UpdateExpenseRequest request) {
        Expense expense = getExpenseForCurrentUser(id);
        expenseMapper.updateEntity(request, expense);
        replaceChildren(expense, request.getItems(), request.getParticipants());
        billCalculatorService.normalizeAmountFromItems(expense);

        if (expense.getSplitType() == SplitType.ITEM_WISE && expense.getItems().isEmpty()) {
            throw new BusinessException(ErrorCode.VALIDATION_ERROR, "Item-wise split requires expense items");
        }

        persistItemsForResolution(expense);
        splitCalculator.calculateAndApply(expense, request.getParticipants());
        if (expense.getSplitType() != SplitType.ITEM_WISE) {
            splitCalculator.resolveAssignedItemIds(expense, request.getParticipants());
        }

        Expense saved = expenseRepository.save(expense);
        balanceService.applyExpenseBalances(saved);
        return expenseMapper.toResponse(saved);
    }

    @Transactional
    public void delete(String id) {
        Expense expense = getExpenseForCurrentUser(id);
        balanceService.reverseExpenseBalances(id);
        expenseRepository.delete(expense);
    }

    @Transactional
    public ExpenseResponse duplicate(String id) {
        Expense source = getExpenseForCurrentUser(id);
        Expense duplicate = Expense.builder()
                .groupId(source.getGroupId())
                .shopId(source.getShopId())
                .shopName(source.getShopName())
                .paidByUserId(source.getPaidByUserId())
                .createdByUserId(SecurityUtils.getCurrentUserId())
                .title(source.getTitle() + " (copy)")
                .amount(source.getAmount())
                .currency(source.getCurrency())
                .category(source.getCategory())
                .notes(source.getNotes())
                .tax(source.getTax())
                .discount(source.getDiscount())
                .tip(source.getTip())
                .serviceCharge(source.getServiceCharge())
                .splitType(source.getSplitType())
                .expenseDate(source.getExpenseDate())
                .build();

        List<ExpenseItemRequest> itemRequests = source.getItems().stream()
                .map(item -> {
                    ExpenseItemRequest req = new ExpenseItemRequest();
                    req.setMenuItemId(item.getMenuItemId());
                    req.setName(item.getName());
                    req.setAmount(item.getAmount());
                    req.setQuantity(item.getQuantity());
                    return req;
                })
                .toList();

        List<ExpenseParticipantRequest> participantRequests = source.getParticipants().stream()
                .map(participant -> {
                    ExpenseParticipantRequest req = new ExpenseParticipantRequest();
                    req.setUserId(participant.getUserId());
                    req.setShareAmount(participant.getShareAmount());
                    req.setWeight(participant.getWeight());
                    req.setPercentage(participant.getPercentage());
                    req.setAssignedItemIds(splitCalculator.readAssignedItemIds(participant.getAssignedItemIds()));
                    return req;
                })
                .toList();

        applyChildren(duplicate, itemRequests, participantRequests);
        persistItemsForResolution(duplicate);
        if (duplicate.getSplitType() == SplitType.ITEM_WISE) {
            remapItemWiseAssignments(source, duplicate, participantRequests);
        }
        splitCalculator.calculateAndApply(duplicate, participantRequests);
        if (duplicate.getSplitType() != SplitType.ITEM_WISE) {
            splitCalculator.resolveAssignedItemIds(duplicate, participantRequests);
        }

        Expense saved = expenseRepository.save(duplicate);
        balanceService.applyExpenseBalances(saved);
        return expenseMapper.toResponse(saved);
    }

    @Transactional(readOnly = true)
    public ExpenseResponse getById(String id) {
        return expenseMapper.toResponse(getExpenseForCurrentUser(id));
    }

    @Transactional(readOnly = true)
    public PageResponse<ExpenseResponse> list(
            String groupId,
            String shopId,
            String category,
            LocalDate from,
            LocalDate to,
            String search,
            Pageable pageable) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        Page<ExpenseResponse> page = expenseRepository
                .findAll(ExpenseSpecifications.withFilters(
                        groupId, shopId, category, from, to, search, currentUserId), pageable)
                .map(expenseMapper::toResponse);
        return PageResponse.from(page);
    }

    @Transactional(readOnly = true)
    public PageResponse<ExpenseTimelineEntryResponse> getRecent(Pageable pageable) {
        return getTimeline(null, null, null, null, null, null, pageable);
    }

    @Transactional(readOnly = true)
    public PageResponse<ExpenseTimelineEntryResponse> getTimeline(
            String groupId,
            String shopId,
            String category,
            LocalDate from,
            LocalDate to,
            String search,
            Pageable pageable) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        Page<ExpenseTimelineEntryResponse> page = expenseRepository
                .findAll(ExpenseSpecifications.withFilters(
                        groupId, shopId, category, from, to, search, currentUserId), pageable)
                .map(this::toTimelineEntry);
        return PageResponse.from(page);
    }

    private ExpenseTimelineEntryResponse toTimelineEntry(Expense expense) {
        return ExpenseTimelineEntryResponse.builder()
                .id(expense.getId())
                .groupId(expense.getGroupId())
                .shopId(expense.getShopId())
                .shopName(expense.getShopName())
                .title(expense.getTitle())
                .grandTotal(expense.getGrandTotal())
                .currency(expense.getCurrency())
                .paidByUserId(expense.getPaidByUserId())
                .splitType(expense.getSplitType())
                .expenseDate(expense.getExpenseDate())
                .participantCount(expense.getParticipants().size())
                .hasReceipt(!expense.getAttachments().isEmpty())
                .createdAt(expense.getCreatedAt())
                .build();
    }

    private void validateRestaurantVisit(String shopId) {
        if (shopId == null || shopId.isBlank()) {
            throw new BusinessException(ErrorCode.VALIDATION_ERROR, "Restaurant shop is required for every expense");
        }
    }

    @Transactional
    public ExpenseAttachmentResponse addAttachment(String id, AddAttachmentRequest request) {
        Expense expense = getExpenseForCurrentUser(id);
        ExpenseAttachment attachment = ExpenseAttachment.builder()
                .expense(expense)
                .fileUrl(request.getFileUrl())
                .fileType(request.getFileType())
                .fileName(request.getFileName())
                .build();
        expense.getAttachments().add(attachment);
        expenseRepository.save(expense);
        return expenseMapper.toAttachmentResponse(attachment);
    }

    private Expense getExpenseForCurrentUser(String id) {
        Expense expense = expenseRepository.findById(id)
                .orElseThrow(() -> new BusinessException(ErrorCode.EXPENSE_NOT_FOUND));
        assertUserCanAccess(expense, SecurityUtils.getCurrentUserId());
        return expense;
    }

    private void assertUserCanAccess(Expense expense, String userId) {
        boolean allowed = expense.getPaidByUserId().equals(userId)
                || expense.getCreatedByUserId().equals(userId)
                || expense.getParticipants().stream().anyMatch(p -> p.getUserId().equals(userId));
        if (!allowed) {
            throw new BusinessException(ErrorCode.EXPENSE_FORBIDDEN);
        }
    }

    private void validateParticipantAccess(List<ExpenseParticipantRequest> participants, String currentUserId, String paidByUserId) {
        boolean involved = paidByUserId.equals(currentUserId)
                || participants.stream().anyMatch(p -> p.getUserId().equals(currentUserId));
        if (!involved) {
            throw new BusinessException(ErrorCode.EXPENSE_FORBIDDEN, "Creator must be the payer or a participant");
        }
    }

    private void applyChildren(
            Expense expense,
            List<ExpenseItemRequest> itemRequests,
            List<ExpenseParticipantRequest> participantRequests) {
        expense.getItems().clear();
        expense.getParticipants().clear();

        if (itemRequests != null) {
            for (ExpenseItemRequest itemRequest : itemRequests) {
                expense.getItems().add(expenseEntityFactory.toItemEntity(itemRequest, expense));
            }
        }

        for (ExpenseParticipantRequest participantRequest : participantRequests) {
            expense.getParticipants().add(expenseEntityFactory.toParticipantEntity(participantRequest, expense));
        }
    }

    private void replaceChildren(
            Expense expense,
            List<ExpenseItemRequest> itemRequests,
            List<ExpenseParticipantRequest> participantRequests) {
        expense.getItems().clear();
        expense.getParticipants().clear();
        applyChildren(expense, itemRequests, participantRequests);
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

    private void remapItemWiseAssignments(
            Expense source,
            Expense duplicate,
            List<ExpenseParticipantRequest> participantRequests) {
        Map<String, String> oldToNewItemId = new HashMap<>();
        for (int i = 0; i < source.getItems().size(); i++) {
            oldToNewItemId.put(source.getItems().get(i).getId(), duplicate.getItems().get(i).getId());
        }

        for (ExpenseParticipantRequest request : participantRequests) {
            if (request.getAssignedItemIds() == null) {
                continue;
            }
            request.setAssignedItemIds(request.getAssignedItemIds().stream()
                    .map(ref -> oldToNewItemId.getOrDefault(ref, ref))
                    .toList());
        }
    }
}

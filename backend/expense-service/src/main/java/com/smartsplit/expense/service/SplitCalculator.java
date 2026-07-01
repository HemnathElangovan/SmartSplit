package com.smartsplit.expense.service;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.common.exception.ErrorCode;
import com.smartsplit.expense.dto.request.ExpenseParticipantRequest;
import com.smartsplit.expense.entity.Expense;
import com.smartsplit.expense.entity.ExpenseItem;
import com.smartsplit.expense.entity.ExpenseParticipant;
import com.smartsplit.expense.entity.SplitType;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;

@Component
@RequiredArgsConstructor
public class SplitCalculator {

    private static final int SCALE = 2;
    private static final RoundingMode ROUNDING = RoundingMode.HALF_UP;

    private final ObjectMapper objectMapper;

    public void calculateAndApply(Expense expense, List<ExpenseParticipantRequest> participantRequests) {
        if (participantRequests == null || participantRequests.isEmpty()) {
            throw new BusinessException(ErrorCode.VALIDATION_ERROR, "At least one participant is required");
        }

        BigDecimal netAmount = expense.getNetAmount();
        List<ExpenseParticipant> participants = expense.getParticipants();

        switch (expense.getSplitType()) {
            case EQUAL -> applyEqualSplit(participants, netAmount);
            case CUSTOM -> applyCustomSplit(participants, participantRequests, netAmount);
            case PERCENTAGE -> applyPercentageSplit(participants, participantRequests, netAmount);
            case WEIGHTED -> applyWeightedSplit(participants, participantRequests, netAmount);
            case ITEM_WISE -> applyItemWiseSplit(expense, participants, participantRequests);
            default -> throw new BusinessException(ErrorCode.VALIDATION_ERROR, "Unsupported split type");
        }
    }

    public void resolveAssignedItemIds(Expense expense, List<ExpenseParticipantRequest> participantRequests) {
        if (expense.getSplitType() != SplitType.ITEM_WISE) {
            return;
        }

        Map<String, String> nameToId = expense.getItems().stream()
                .collect(Collectors.toMap(ExpenseItem::getName, ExpenseItem::getId, (a, b) -> a));
        Map<String, String> idLookup = expense.getItems().stream()
                .collect(Collectors.toMap(ExpenseItem::getId, ExpenseItem::getId));

        for (int i = 0; i < expense.getParticipants().size(); i++) {
            ExpenseParticipant participant = expense.getParticipants().get(i);
            ExpenseParticipantRequest request = participantRequests.get(i);
            if (request.getAssignedItemIds() == null || request.getAssignedItemIds().isEmpty()) {
                participant.setAssignedItemIds(null);
                continue;
            }
            List<String> resolved = request.getAssignedItemIds().stream()
                    .map(ref -> resolveItemReference(ref, nameToId, idLookup))
                    .filter(Objects::nonNull)
                    .distinct()
                    .toList();
            participant.setAssignedItemIds(writeJson(resolved));
        }
    }

    private void applyEqualSplit(List<ExpenseParticipant> participants, BigDecimal netAmount) {
        int count = participants.size();
        BigDecimal baseShare = netAmount.divide(BigDecimal.valueOf(count), SCALE, ROUNDING);
        BigDecimal allocated = BigDecimal.ZERO;

        for (int i = 0; i < participants.size(); i++) {
            BigDecimal share;
            if (i == participants.size() - 1) {
                share = netAmount.subtract(allocated);
            } else {
                share = baseShare;
                allocated = allocated.add(share);
            }
            participants.get(i).setShareAmount(share);
        }
    }

    private void applyCustomSplit(
            List<ExpenseParticipant> participants,
            List<ExpenseParticipantRequest> requests,
            BigDecimal netAmount) {
        BigDecimal total = BigDecimal.ZERO;
        for (int i = 0; i < participants.size(); i++) {
            BigDecimal share = requests.get(i).getShareAmount();
            if (share == null) {
                throw new BusinessException(ErrorCode.VALIDATION_ERROR, "Custom split requires share amounts");
            }
            participants.get(i).setShareAmount(share.setScale(SCALE, ROUNDING));
            total = total.add(share);
        }
        if (total.setScale(SCALE, ROUNDING).compareTo(netAmount.setScale(SCALE, ROUNDING)) != 0) {
            throw new BusinessException(
                    ErrorCode.VALIDATION_ERROR,
                    "Custom share amounts must sum to the net expense total");
        }
    }

    private void applyPercentageSplit(
            List<ExpenseParticipant> participants,
            List<ExpenseParticipantRequest> requests,
            BigDecimal netAmount) {
        BigDecimal totalPercentage = BigDecimal.ZERO;
        BigDecimal allocated = BigDecimal.ZERO;

        for (int i = 0; i < participants.size(); i++) {
            BigDecimal percentage = requests.get(i).getPercentage();
            if (percentage == null) {
                throw new BusinessException(ErrorCode.VALIDATION_ERROR, "Percentage split requires percentages");
            }
            participants.get(i).setPercentage(percentage);
            totalPercentage = totalPercentage.add(percentage);

            BigDecimal share;
            if (i == participants.size() - 1) {
                share = netAmount.subtract(allocated);
            } else {
                share = netAmount.multiply(percentage).divide(BigDecimal.valueOf(100), SCALE, ROUNDING);
                allocated = allocated.add(share);
            }
            participants.get(i).setShareAmount(share);
        }

        if (totalPercentage.setScale(SCALE, ROUNDING).compareTo(BigDecimal.valueOf(100)) != 0) {
            throw new BusinessException(ErrorCode.VALIDATION_ERROR, "Percentages must sum to 100");
        }
    }

    private void applyWeightedSplit(
            List<ExpenseParticipant> participants,
            List<ExpenseParticipantRequest> requests,
            BigDecimal netAmount) {
        int totalWeight = 0;
        for (ExpenseParticipantRequest request : requests) {
            if (request.getWeight() == null || request.getWeight() < 1) {
                throw new BusinessException(ErrorCode.VALIDATION_ERROR, "Weighted split requires positive weights");
            }
            totalWeight += request.getWeight();
        }

        BigDecimal allocated = BigDecimal.ZERO;
        for (int i = 0; i < participants.size(); i++) {
            int weight = requests.get(i).getWeight();
            participants.get(i).setWeight(weight);

            BigDecimal share;
            if (i == participants.size() - 1) {
                share = netAmount.subtract(allocated);
            } else {
                share = netAmount
                        .multiply(BigDecimal.valueOf(weight))
                        .divide(BigDecimal.valueOf(totalWeight), SCALE, ROUNDING);
                allocated = allocated.add(share);
            }
            participants.get(i).setShareAmount(share);
        }
    }

    private void applyItemWiseSplit(
            Expense expense,
            List<ExpenseParticipant> participants,
            List<ExpenseParticipantRequest> requests) {
        Map<String, ExpenseItem> itemsById = expense.getItems().stream()
                .collect(Collectors.toMap(ExpenseItem::getId, item -> item));
        Map<String, ExpenseItem> itemsByName = expense.getItems().stream()
                .collect(Collectors.toMap(ExpenseItem::getName, item -> item, (a, b) -> a));

        Set<String> assignedItemIds = new HashSet<>();
        BigDecimal netAmount = expense.getNetAmount();
        BigDecimal allocated = BigDecimal.ZERO;

        for (int i = 0; i < participants.size(); i++) {
            ExpenseParticipant participant = participants.get(i);
            List<String> refs = requests.get(i).getAssignedItemIds();
            if (refs == null || refs.isEmpty()) {
                participant.setShareAmount(BigDecimal.ZERO.setScale(SCALE, ROUNDING));
                participant.setAssignedItemIds(null);
                continue;
            }

            BigDecimal share = BigDecimal.ZERO;
            List<String> resolvedIds = new ArrayList<>();
            for (String ref : refs) {
                ExpenseItem item = itemsById.get(ref);
                if (item == null) {
                    item = itemsByName.get(ref);
                }
                if (item == null) {
                    throw new BusinessException(ErrorCode.VALIDATION_ERROR, "Unknown item reference: " + ref);
                }
                if (!assignedItemIds.add(item.getId())) {
                    throw new BusinessException(ErrorCode.VALIDATION_ERROR, "Item assigned to multiple participants: " + item.getName());
                }
                share = share.add(item.getLineTotal());
                resolvedIds.add(item.getId());
            }

            participant.setAssignedItemIds(writeJson(resolvedIds));
            participant.setShareAmount(share.setScale(SCALE, ROUNDING));
            allocated = allocated.add(share);
        }

        if (allocated.setScale(SCALE, ROUNDING).compareTo(netAmount.setScale(SCALE, ROUNDING)) != 0) {
            throw new BusinessException(
                    ErrorCode.VALIDATION_ERROR,
                    "Item-wise shares must cover the full net expense total");
        }
    }

    private String resolveItemReference(String ref, Map<String, String> nameToId, Map<String, String> idLookup) {
        if (idLookup.containsKey(ref)) {
            return ref;
        }
        return nameToId.get(ref);
    }

    private String writeJson(List<String> values) {
        try {
            return objectMapper.writeValueAsString(values);
        } catch (JsonProcessingException e) {
            throw new BusinessException(ErrorCode.INTERNAL_ERROR, "Failed to serialize assigned item ids");
        }
    }

    public List<String> readAssignedItemIds(String json) {
        if (json == null || json.isBlank()) {
            return List.of();
        }
        try {
            return objectMapper.readValue(json, new TypeReference<List<String>>() {});
        } catch (JsonProcessingException e) {
            return List.of();
        }
    }
}

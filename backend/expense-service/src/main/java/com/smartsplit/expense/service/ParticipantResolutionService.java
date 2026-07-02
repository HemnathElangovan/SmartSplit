package com.smartsplit.expense.service;

import com.smartsplit.common.dto.ApiResponse;
import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.common.exception.ErrorCode;
import com.smartsplit.expense.client.GroupMemberClient;
import com.smartsplit.expense.client.dto.GroupMemberClientResponse;
import com.smartsplit.expense.dto.request.ExpenseParticipantRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
public class ParticipantResolutionService {

    private final GroupMemberClient groupMemberClient;

    public List<ExpenseParticipantRequest> resolveParticipants(
            String groupId,
            List<ExpenseParticipantRequest> participants) {
        if (participants != null && !participants.isEmpty()) {
            return participants;
        }

        ApiResponse<List<GroupMemberClientResponse>> response = groupMemberClient.listMembers(groupId);
        if (response == null || !response.isSuccess() || response.getData() == null) {
            throw new BusinessException(ErrorCode.VALIDATION_ERROR, "Unable to load group members");
        }

        List<GroupMemberClientResponse> members = response.getData();
        if (members.isEmpty()) {
            throw new BusinessException(ErrorCode.VALIDATION_ERROR, "Group has no members to include in the expense");
        }

        List<ExpenseParticipantRequest> resolved = new ArrayList<>();
        for (GroupMemberClientResponse member : members) {
            ExpenseParticipantRequest participant = new ExpenseParticipantRequest();
            participant.setUserId(member.getUserId());
            resolved.add(participant);
        }
        return resolved;
    }
}

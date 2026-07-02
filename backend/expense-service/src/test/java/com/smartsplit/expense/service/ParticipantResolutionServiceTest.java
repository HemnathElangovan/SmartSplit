package com.smartsplit.expense.service;

import com.smartsplit.common.dto.ApiResponse;
import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.expense.client.GroupMemberClient;
import com.smartsplit.expense.client.dto.GroupMemberClientResponse;
import com.smartsplit.expense.dto.request.ExpenseParticipantRequest;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class ParticipantResolutionServiceTest {

    @Mock
    private GroupMemberClient groupMemberClient;

    @InjectMocks
    private ParticipantResolutionService participantResolutionService;

    @Test
    void resolveParticipants_shouldReturnProvidedParticipantsWhenPresent() {
        ExpenseParticipantRequest participant = new ExpenseParticipantRequest();
        participant.setUserId("user-1");

        List<ExpenseParticipantRequest> resolved = participantResolutionService.resolveParticipants(
                "group-1", List.of(participant));

        assertThat(resolved).hasSize(1);
        assertThat(resolved.getFirst().getUserId()).isEqualTo("user-1");
    }

    @Test
    void resolveParticipants_shouldLoadAllGroupMembersWhenEmpty() {
        GroupMemberClientResponse user1 = new GroupMemberClientResponse();
        user1.setUserId("user-1");
        GroupMemberClientResponse user2 = new GroupMemberClientResponse();
        user2.setUserId("user-2");

        when(groupMemberClient.listMembers("group-1"))
                .thenReturn(ApiResponse.success(List.of(user1, user2)));

        List<ExpenseParticipantRequest> resolved = participantResolutionService.resolveParticipants(
                "group-1", List.of());

        assertThat(resolved).extracting(ExpenseParticipantRequest::getUserId)
                .containsExactly("user-1", "user-2");
    }

    @Test
    void resolveParticipants_shouldThrowWhenGroupHasNoMembers() {
        when(groupMemberClient.listMembers("group-1"))
                .thenReturn(ApiResponse.success(List.of()));

        org.junit.jupiter.api.Assertions.assertThrows(
                BusinessException.class,
                () -> participantResolutionService.resolveParticipants("group-1", null));
    }
}

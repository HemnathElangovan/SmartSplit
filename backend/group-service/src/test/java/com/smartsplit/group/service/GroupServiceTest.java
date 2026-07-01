package com.smartsplit.group.service;

import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.common.exception.ErrorCode;
import com.smartsplit.group.dto.request.CreateGroupRequest;
import com.smartsplit.group.dto.request.InviteMemberRequest;
import com.smartsplit.group.dto.request.JoinGroupRequest;
import com.smartsplit.group.entity.Group;
import com.smartsplit.group.entity.GroupInvitationStatus;
import com.smartsplit.group.entity.GroupMember;
import com.smartsplit.group.entity.GroupRole;
import com.smartsplit.group.mapper.GroupMapperImpl;
import com.smartsplit.group.repository.GroupInvitationRepository;
import com.smartsplit.group.repository.GroupMemberRepository;
import com.smartsplit.group.repository.GroupRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;

import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class GroupServiceTest {

    @Mock
    private GroupRepository groupRepository;
    @Mock
    private GroupMemberRepository groupMemberRepository;
    @Mock
    private GroupInvitationRepository groupInvitationRepository;

    private GroupService groupService;

    @BeforeEach
    void setUp() {
        groupService = new GroupService(
                groupRepository, groupMemberRepository, groupInvitationRepository, new GroupMapperImpl());
        SecurityContextHolder.getContext().setAuthentication(
                new UsernamePasswordAuthenticationToken("user-1", null));
    }

    @Test
    void createGroup_shouldCreateGroupWithOwner() {
        CreateGroupRequest request = new CreateGroupRequest();
        request.setName("Trip Group");
        request.setDescription("Vacation expenses");
        request.setMyDisplayName("User One");

        when(groupRepository.existsByInviteCode(anyString())).thenReturn(false);
        when(groupRepository.save(any())).thenAnswer(inv -> {
            Group group = inv.getArgument(0, Group.class);
            group.setId("group-1");
            return group;
        });
        when(groupMemberRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));
        when(groupMemberRepository.countByGroupId("group-1")).thenReturn(1L);
        when(groupMemberRepository.findByGroupIdAndUserId("group-1", "user-1"))
                .thenReturn(Optional.of(GroupMember.builder()
                        .groupId("group-1")
                        .userId("user-1")
                        .role(GroupRole.OWNER)
                        .displayName("User One")
                        .build()));

        var response = groupService.createGroup(request);

        assertThat(response.getId()).isEqualTo("group-1");
        assertThat(response.getName()).isEqualTo("Trip Group");
        assertThat(response.getMyRole()).isEqualTo("OWNER");
        assertThat(response.getMemberCount()).isEqualTo(1);
        verify(groupMemberRepository).save(any(GroupMember.class));
    }

    @Test
    void joinGroup_shouldAddMemberWhenInviteCodeMatches() {
        JoinGroupRequest request = new JoinGroupRequest();
        request.setInviteCode("ABCD1234");
        request.setDisplayName("User Two");

        Group group = Group.builder()
                .id("group-1")
                .name("Trip Group")
                .inviteCode("ABCD1234")
                .createdBy("user-1")
                .build();

        when(groupRepository.findById("group-1")).thenReturn(Optional.of(group));
        when(groupMemberRepository.existsByGroupIdAndUserId("group-1", "user-1")).thenReturn(false);
        when(groupMemberRepository.save(any())).thenAnswer(inv -> {
            GroupMember member = inv.getArgument(0, GroupMember.class);
            member.setId("member-1");
            return member;
        });

        var response = groupService.joinGroup("group-1", request);

        assertThat(response.getUserId()).isEqualTo("user-1");
        assertThat(response.getRole()).isEqualTo("MEMBER");
        assertThat(response.getDisplayName()).isEqualTo("User Two");
    }

    @Test
    void joinGroup_shouldRejectInvalidInviteCode() {
        JoinGroupRequest request = new JoinGroupRequest();
        request.setInviteCode("WRONGCODE");
        request.setDisplayName("User Two");

        Group group = Group.builder()
                .id("group-1")
                .inviteCode("ABCD1234")
                .build();

        when(groupRepository.findById("group-1")).thenReturn(Optional.of(group));

        assertThatThrownBy(() -> groupService.joinGroup("group-1", request))
                .isInstanceOf(BusinessException.class)
                .hasMessageContaining("Invalid invite code");
        verify(groupMemberRepository, never()).save(any());
    }

    @Test
    void deleteGroup_shouldRejectNonOwner() {
        when(groupRepository.findById("group-1")).thenReturn(Optional.of(
                Group.builder().id("group-1").name("Trip").build()));
        when(groupMemberRepository.findByGroupIdAndUserId("group-1", "user-1"))
                .thenReturn(Optional.of(GroupMember.builder()
                        .groupId("group-1")
                        .userId("user-1")
                        .role(GroupRole.MEMBER)
                        .build()));

        assertThatThrownBy(() -> groupService.deleteGroup("group-1"))
                .isInstanceOf(BusinessException.class)
                .extracting("errorCode")
                .isEqualTo(ErrorCode.GROUP_FORBIDDEN);
        verify(groupRepository, never()).deleteById(anyString());
    }

    @Test
    void inviteMember_shouldCreatePendingInvitation() {
        InviteMemberRequest request = new InviteMemberRequest();
        request.setUserId("user-2");
        request.setDisplayName("User Two");
        request.setMessage("Join us!");

        Group group = Group.builder()
                .id("group-1")
                .name("Trip Group")
                .allowMemberInvites(true)
                .build();

        when(groupRepository.findById("group-1")).thenReturn(Optional.of(group));
        when(groupMemberRepository.findByGroupIdAndUserId("group-1", "user-1"))
                .thenReturn(Optional.of(GroupMember.builder()
                        .groupId("group-1")
                        .userId("user-1")
                        .role(GroupRole.ADMIN)
                        .build()));
        when(groupMemberRepository.existsByGroupIdAndUserId("group-1", "user-2")).thenReturn(false);
        when(groupInvitationRepository.existsByGroupIdAndInviteeIdAndStatus(
                "group-1", "user-2", GroupInvitationStatus.PENDING)).thenReturn(false);
        when(groupInvitationRepository.save(any())).thenAnswer(inv -> {
            var invitation = inv.getArgument(0, com.smartsplit.group.entity.GroupInvitation.class);
            invitation.setId("inv-1");
            return invitation;
        });

        var response = groupService.inviteMember("group-1", request);

        assertThat(response.getId()).isEqualTo("inv-1");
        assertThat(response.getInviteeId()).isEqualTo("user-2");
        assertThat(response.getGroupName()).isEqualTo("Trip Group");
        assertThat(response.getStatus()).isEqualTo("PENDING");
    }
}

package com.smartsplit.group.service;

import com.smartsplit.common.dto.PageResponse;
import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.common.exception.ErrorCode;
import com.smartsplit.common.security.SecurityUtils;
import com.smartsplit.group.dto.request.CreateGroupRequest;
import com.smartsplit.group.dto.request.InviteMemberRequest;
import com.smartsplit.group.dto.request.JoinGroupRequest;
import com.smartsplit.group.dto.request.UpdateGroupRequest;
import com.smartsplit.group.dto.response.GroupDetailResponse;
import com.smartsplit.group.dto.response.GroupInvitationResponse;
import com.smartsplit.group.dto.response.GroupMemberResponse;
import com.smartsplit.group.dto.response.GroupResponse;
import com.smartsplit.group.entity.Group;
import com.smartsplit.group.entity.GroupInvitation;
import com.smartsplit.group.entity.GroupInvitationStatus;
import com.smartsplit.group.entity.GroupMember;
import com.smartsplit.group.entity.GroupRole;
import com.smartsplit.group.mapper.GroupMapper;
import com.smartsplit.group.repository.GroupInvitationRepository;
import com.smartsplit.group.repository.GroupMemberRepository;
import com.smartsplit.group.repository.GroupRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.security.SecureRandom;
import java.util.List;

@Service
@RequiredArgsConstructor
public class GroupService {

    private static final String INVITE_CODE_CHARS = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    private static final int INVITE_CODE_LENGTH = 8;

    private final GroupRepository groupRepository;
    private final GroupMemberRepository groupMemberRepository;
    private final GroupInvitationRepository groupInvitationRepository;
    private final GroupMapper groupMapper;
    private final SecureRandom secureRandom = new SecureRandom();

    @Transactional
    public GroupResponse createGroup(CreateGroupRequest request) {
        String currentUserId = SecurityUtils.getCurrentUserId();

        Group group = Group.builder()
                .name(request.getName())
                .description(request.getDescription())
                .inviteCode(generateUniqueInviteCode())
                .defaultCurrency(request.getDefaultCurrency() != null ? request.getDefaultCurrency() : "USD")
                .simplifyDebts(request.getSimplifyDebts() == null || request.getSimplifyDebts())
                .allowMemberInvites(request.getAllowMemberInvites() == null || request.getAllowMemberInvites())
                .createdBy(currentUserId)
                .build();
        group = groupRepository.save(group);

        groupMemberRepository.save(GroupMember.builder()
                .groupId(group.getId())
                .userId(currentUserId)
                .role(GroupRole.OWNER)
                .displayName(request.getMyDisplayName())
                .email(request.getMyEmail())
                .avatarUrl(request.getMyAvatarUrl())
                .build());

        return toGroupResponse(group, currentUserId);
    }

    @Transactional(readOnly = true)
    public PageResponse<GroupResponse> listUserGroups(Pageable pageable) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        Page<GroupMember> membershipPage = groupMemberRepository.findByUserId(currentUserId, pageable);
        List<GroupResponse> content = membershipPage.getContent().stream()
                .map(membership -> groupRepository.findById(membership.getGroupId()).orElseThrow())
                .map(group -> toGroupResponse(group, currentUserId))
                .toList();
        Page<GroupResponse> page = new PageImpl<>(content, pageable, membershipPage.getTotalElements());
        return PageResponse.from(page);
    }

    @Transactional(readOnly = true)
    public GroupDetailResponse getGroupDetails(String groupId) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        Group group = findGroupOrThrow(groupId);
        requireMembership(groupId, currentUserId);

        GroupDetailResponse response = groupMapper.toGroupDetailResponse(group);
        enrichGroupDetail(response, group, currentUserId);
        response.setMembers(groupMemberRepository.findByGroupId(groupId).stream()
                .map(groupMapper::toMemberResponse)
                .toList());
        return response;
    }

    @Transactional
    public GroupResponse updateGroup(String groupId, UpdateGroupRequest request) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        Group group = findGroupOrThrow(groupId);
        GroupMember member = requireMembership(groupId, currentUserId);
        requireAdminOrOwner(member);

        if (request.getName() != null) {
            group.setName(request.getName());
        }
        if (request.getDescription() != null) {
            group.setDescription(request.getDescription());
        }
        if (request.getDefaultCurrency() != null) {
            group.setDefaultCurrency(request.getDefaultCurrency());
        }
        if (request.getSimplifyDebts() != null) {
            group.setSimplifyDebts(request.getSimplifyDebts());
        }
        if (request.getAllowMemberInvites() != null) {
            group.setAllowMemberInvites(request.getAllowMemberInvites());
        }

        group = groupRepository.save(group);
        return toGroupResponse(group, currentUserId);
    }

    @Transactional
    public void deleteGroup(String groupId) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        findGroupOrThrow(groupId);
        GroupMember member = requireMembership(groupId, currentUserId);
        if (member.getRole() != GroupRole.OWNER) {
            throw new BusinessException(ErrorCode.GROUP_FORBIDDEN, "Only the group owner can delete the group");
        }
        groupRepository.deleteById(groupId);
    }

    @Transactional
    public GroupMemberResponse joinGroup(String groupId, JoinGroupRequest request) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        Group group = findGroupOrThrow(groupId);

        if (!group.getInviteCode().equals(request.getInviteCode())) {
            throw new BusinessException(ErrorCode.CONFLICT, "Invalid invite code");
        }
        if (groupMemberRepository.existsByGroupIdAndUserId(groupId, currentUserId)) {
            throw new BusinessException(ErrorCode.CONFLICT, "Already a member of this group");
        }

        GroupMember member = groupMemberRepository.save(GroupMember.builder()
                .groupId(groupId)
                .userId(currentUserId)
                .role(GroupRole.MEMBER)
                .displayName(request.getDisplayName())
                .email(request.getEmail())
                .avatarUrl(request.getAvatarUrl())
                .build());
        return groupMapper.toMemberResponse(member);
    }

    @Transactional
    public void leaveGroup(String groupId) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        GroupMember member = requireMembership(groupId, currentUserId);
        if (member.getRole() == GroupRole.OWNER) {
            throw new BusinessException(ErrorCode.CONFLICT, "Group owner cannot leave; transfer ownership or delete the group");
        }
        groupMemberRepository.deleteByGroupIdAndUserId(groupId, currentUserId);
    }

    @Transactional
    public GroupInvitationResponse inviteMember(String groupId, InviteMemberRequest request) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        Group group = findGroupOrThrow(groupId);
        GroupMember inviter = requireMembership(groupId, currentUserId);
        requireInvitePermission(group, inviter);

        if (currentUserId.equals(request.getUserId())) {
            throw new BusinessException(ErrorCode.CONFLICT, "Cannot invite yourself");
        }
        if (groupMemberRepository.existsByGroupIdAndUserId(groupId, request.getUserId())) {
            throw new BusinessException(ErrorCode.CONFLICT, "User is already a member of this group");
        }
        if (groupInvitationRepository.existsByGroupIdAndInviteeIdAndStatus(
                groupId, request.getUserId(), GroupInvitationStatus.PENDING)) {
            throw new BusinessException(ErrorCode.CONFLICT, "A pending invitation already exists for this user");
        }

        GroupInvitation invitation = groupInvitationRepository.save(GroupInvitation.builder()
                .groupId(groupId)
                .inviterId(currentUserId)
                .inviteeId(request.getUserId())
                .inviteeDisplayName(request.getDisplayName())
                .inviteeEmail(request.getEmail())
                .message(request.getMessage())
                .status(GroupInvitationStatus.PENDING)
                .build());

        return toInvitationResponse(invitation, group.getName());
    }

    @Transactional
    public void removeMember(String groupId, String userId) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        GroupMember actor = requireMembership(groupId, currentUserId);
        GroupMember target = groupMemberRepository.findByGroupIdAndUserId(groupId, userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.GROUP_MEMBER_NOT_FOUND));

        if (target.getRole() == GroupRole.OWNER) {
            throw new BusinessException(ErrorCode.GROUP_FORBIDDEN, "Cannot remove the group owner");
        }
        if (actor.getRole() == GroupRole.MEMBER) {
            throw new BusinessException(ErrorCode.GROUP_FORBIDDEN);
        }
        if (actor.getRole() == GroupRole.ADMIN && target.getRole() == GroupRole.ADMIN) {
            throw new BusinessException(ErrorCode.GROUP_FORBIDDEN, "Admins cannot remove other admins");
        }

        groupMemberRepository.deleteByGroupIdAndUserId(groupId, userId);
    }

    @Transactional(readOnly = true)
    public List<GroupMemberResponse> listMembers(String groupId) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        requireMembership(groupId, currentUserId);
        return groupMemberRepository.findByGroupId(groupId).stream()
                .map(groupMapper::toMemberResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<GroupInvitationResponse> listPendingInvitations() {
        String currentUserId = SecurityUtils.getCurrentUserId();
        return groupInvitationRepository.findByInviteeIdAndStatus(currentUserId, GroupInvitationStatus.PENDING)
                .stream()
                .map(invitation -> {
                    String groupName = groupRepository.findById(invitation.getGroupId())
                            .map(Group::getName)
                            .orElse(null);
                    return toInvitationResponse(invitation, groupName);
                })
                .toList();
    }

    @Transactional
    public GroupMemberResponse acceptInvitation(String invitationId) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        GroupInvitation invitation = groupInvitationRepository.findByIdAndInviteeId(invitationId, currentUserId)
                .orElseThrow(() -> new BusinessException(ErrorCode.GROUP_INVITE_NOT_FOUND));

        if (invitation.getStatus() != GroupInvitationStatus.PENDING) {
            throw new BusinessException(ErrorCode.CONFLICT, "Invitation is not pending");
        }
        if (groupMemberRepository.existsByGroupIdAndUserId(invitation.getGroupId(), currentUserId)) {
            throw new BusinessException(ErrorCode.CONFLICT, "Already a member of this group");
        }

        invitation.setStatus(GroupInvitationStatus.ACCEPTED);
        groupInvitationRepository.save(invitation);

        GroupMember member = groupMemberRepository.save(GroupMember.builder()
                .groupId(invitation.getGroupId())
                .userId(currentUserId)
                .role(GroupRole.MEMBER)
                .displayName(invitation.getInviteeDisplayName())
                .email(invitation.getInviteeEmail())
                .build());
        return groupMapper.toMemberResponse(member);
    }

    @Transactional
    public GroupInvitationResponse rejectInvitation(String invitationId) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        GroupInvitation invitation = groupInvitationRepository.findByIdAndInviteeId(invitationId, currentUserId)
                .orElseThrow(() -> new BusinessException(ErrorCode.GROUP_INVITE_NOT_FOUND));

        if (invitation.getStatus() != GroupInvitationStatus.PENDING) {
            throw new BusinessException(ErrorCode.CONFLICT, "Invitation is not pending");
        }

        invitation.setStatus(GroupInvitationStatus.REJECTED);
        invitation = groupInvitationRepository.save(invitation);

        String groupName = groupRepository.findById(invitation.getGroupId())
                .map(Group::getName)
                .orElse(null);
        return toInvitationResponse(invitation, groupName);
    }

    private Group findGroupOrThrow(String groupId) {
        return groupRepository.findById(groupId)
                .orElseThrow(() -> new BusinessException(ErrorCode.GROUP_NOT_FOUND));
    }

    private GroupMember requireMembership(String groupId, String userId) {
        return groupMemberRepository.findByGroupIdAndUserId(groupId, userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.GROUP_FORBIDDEN));
    }

    private void requireAdminOrOwner(GroupMember member) {
        if (member.getRole() != GroupRole.OWNER && member.getRole() != GroupRole.ADMIN) {
            throw new BusinessException(ErrorCode.GROUP_FORBIDDEN);
        }
    }

    private void requireInvitePermission(Group group, GroupMember member) {
        if (member.getRole() == GroupRole.OWNER || member.getRole() == GroupRole.ADMIN) {
            return;
        }
        if (member.getRole() == GroupRole.MEMBER && group.isAllowMemberInvites()) {
            return;
        }
        throw new BusinessException(ErrorCode.GROUP_FORBIDDEN);
    }

    private GroupResponse toGroupResponse(Group group, String userId) {
        GroupResponse response = groupMapper.toGroupResponse(group);
        enrichGroupSummary(response, group, userId);
        return response;
    }

    private void enrichGroupSummary(GroupResponse response, Group group, String userId) {
        response.setMemberCount(groupMemberRepository.countByGroupId(group.getId()));
        groupMemberRepository.findByGroupIdAndUserId(group.getId(), userId)
                .ifPresent(member -> response.setMyRole(member.getRole().name()));
    }

    private void enrichGroupDetail(GroupDetailResponse response, Group group, String userId) {
        response.setMemberCount(groupMemberRepository.countByGroupId(group.getId()));
        groupMemberRepository.findByGroupIdAndUserId(group.getId(), userId)
                .ifPresent(member -> response.setMyRole(member.getRole().name()));
    }

    private GroupInvitationResponse toInvitationResponse(GroupInvitation invitation, String groupName) {
        GroupInvitationResponse response = groupMapper.toInvitationResponse(invitation);
        response.setGroupName(groupName);
        return response;
    }

    private String generateUniqueInviteCode() {
        String code;
        do {
            code = randomInviteCode();
        } while (groupRepository.existsByInviteCode(code));
        return code;
    }

    private String randomInviteCode() {
        StringBuilder builder = new StringBuilder(INVITE_CODE_LENGTH);
        for (int i = 0; i < INVITE_CODE_LENGTH; i++) {
            builder.append(INVITE_CODE_CHARS.charAt(secureRandom.nextInt(INVITE_CODE_CHARS.length())));
        }
        return builder.toString();
    }
}

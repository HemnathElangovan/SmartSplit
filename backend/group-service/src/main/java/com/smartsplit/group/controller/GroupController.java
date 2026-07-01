package com.smartsplit.group.controller;

import com.smartsplit.common.dto.ApiResponse;
import com.smartsplit.common.dto.PageResponse;
import com.smartsplit.group.dto.request.CreateGroupRequest;
import com.smartsplit.group.dto.request.InviteMemberRequest;
import com.smartsplit.group.dto.request.JoinGroupRequest;
import com.smartsplit.group.dto.request.UpdateGroupRequest;
import com.smartsplit.group.dto.response.GroupDetailResponse;
import com.smartsplit.group.dto.response.GroupInvitationResponse;
import com.smartsplit.group.dto.response.GroupMemberResponse;
import com.smartsplit.group.dto.response.GroupResponse;
import com.smartsplit.group.service.GroupService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/groups")
@RequiredArgsConstructor
@Tag(name = "Groups", description = "Group management APIs")
public class GroupController {

    private final GroupService groupService;

    @PostMapping
    @Operation(summary = "Create a new group")
    public ResponseEntity<ApiResponse<GroupResponse>> createGroup(
            @Valid @RequestBody CreateGroupRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Group created", groupService.createGroup(request)));
    }

    @GetMapping
    @Operation(summary = "List groups for the current user")
    public ResponseEntity<ApiResponse<PageResponse<GroupResponse>>> listGroups(
            @PageableDefault(size = 20, sort = "joinedAt", direction = Sort.Direction.DESC) Pageable pageable) {
        return ResponseEntity.ok(ApiResponse.success(groupService.listUserGroups(pageable)));
    }

    @GetMapping("/{id}")
    @Operation(summary = "Get group details")
    public ResponseEntity<ApiResponse<GroupDetailResponse>> getGroup(@PathVariable String id) {
        return ResponseEntity.ok(ApiResponse.success(groupService.getGroupDetails(id)));
    }

    @PutMapping("/{id}")
    @Operation(summary = "Update group settings")
    public ResponseEntity<ApiResponse<GroupResponse>> updateGroup(
            @PathVariable String id,
            @Valid @RequestBody UpdateGroupRequest request) {
        return ResponseEntity.ok(ApiResponse.success("Group updated", groupService.updateGroup(id, request)));
    }

    @DeleteMapping("/{id}")
    @Operation(summary = "Delete a group (owner only)")
    public ResponseEntity<ApiResponse<Void>> deleteGroup(@PathVariable String id) {
        groupService.deleteGroup(id);
        return ResponseEntity.ok(ApiResponse.success("Group deleted", null));
    }

    @PostMapping("/{id}/join")
    @Operation(summary = "Join a group using an invite code")
    public ResponseEntity<ApiResponse<GroupMemberResponse>> joinGroup(
            @PathVariable String id,
            @Valid @RequestBody JoinGroupRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Joined group", groupService.joinGroup(id, request)));
    }

    @PostMapping("/{id}/leave")
    @Operation(summary = "Leave a group")
    public ResponseEntity<ApiResponse<Void>> leaveGroup(@PathVariable String id) {
        groupService.leaveGroup(id);
        return ResponseEntity.ok(ApiResponse.success("Left group", null));
    }

    @PostMapping("/{id}/invite")
    @Operation(summary = "Invite a user to the group")
    public ResponseEntity<ApiResponse<GroupInvitationResponse>> inviteMember(
            @PathVariable String id,
            @Valid @RequestBody InviteMemberRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Invitation sent", groupService.inviteMember(id, request)));
    }

    @DeleteMapping("/{id}/members/{userId}")
    @Operation(summary = "Remove a member from the group")
    public ResponseEntity<ApiResponse<Void>> removeMember(
            @PathVariable String id,
            @PathVariable String userId) {
        groupService.removeMember(id, userId);
        return ResponseEntity.ok(ApiResponse.success("Member removed", null));
    }

    @GetMapping("/{id}/members")
    @Operation(summary = "List group members")
    public ResponseEntity<ApiResponse<List<GroupMemberResponse>>> listMembers(@PathVariable String id) {
        return ResponseEntity.ok(ApiResponse.success(groupService.listMembers(id)));
    }

    @GetMapping("/invitations/pending")
    @Operation(summary = "List pending group invitations for the current user")
    public ResponseEntity<ApiResponse<List<GroupInvitationResponse>>> pendingInvitations() {
        return ResponseEntity.ok(ApiResponse.success(groupService.listPendingInvitations()));
    }

    @PutMapping("/invitations/{id}/accept")
    @Operation(summary = "Accept a group invitation")
    public ResponseEntity<ApiResponse<GroupMemberResponse>> acceptInvitation(@PathVariable String id) {
        return ResponseEntity.ok(ApiResponse.success(
                "Invitation accepted", groupService.acceptInvitation(id)));
    }

    @PutMapping("/invitations/{id}/reject")
    @Operation(summary = "Reject a group invitation")
    public ResponseEntity<ApiResponse<GroupInvitationResponse>> rejectInvitation(@PathVariable String id) {
        return ResponseEntity.ok(ApiResponse.success(
                "Invitation rejected", groupService.rejectInvitation(id)));
    }
}

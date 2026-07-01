package com.smartsplit.friend.controller;

import com.smartsplit.common.dto.ApiResponse;
import com.smartsplit.common.dto.PageResponse;
import com.smartsplit.friend.dto.request.AcceptFriendRequest;
import com.smartsplit.friend.dto.request.CreateFriendRequest;
import com.smartsplit.friend.dto.response.FriendRequestResponse;
import com.smartsplit.friend.dto.response.FriendResponse;
import com.smartsplit.friend.service.FriendService;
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
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/friends")
@RequiredArgsConstructor
@Tag(name = "Friends", description = "Friend management APIs")
public class FriendController {

    private final FriendService friendService;

    @PostMapping("/request")
    @Operation(summary = "Send a friend request")
    public ResponseEntity<ApiResponse<FriendRequestResponse>> sendRequest(
            @Valid @RequestBody CreateFriendRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Friend request sent", friendService.sendRequest(request)));
    }

    @PutMapping("/request/{id}/accept")
    @Operation(summary = "Accept a friend request")
    public ResponseEntity<ApiResponse<FriendResponse>> acceptRequest(
            @PathVariable String id,
            @Valid @RequestBody AcceptFriendRequest request) {
        return ResponseEntity.ok(ApiResponse.success(
                "Friend request accepted",
                friendService.acceptRequest(id, request)));
    }

    @PutMapping("/request/{id}/reject")
    @Operation(summary = "Reject a friend request")
    public ResponseEntity<ApiResponse<FriendRequestResponse>> rejectRequest(@PathVariable String id) {
        return ResponseEntity.ok(ApiResponse.success(
                "Friend request rejected", friendService.rejectRequest(id)));
    }

    @DeleteMapping("/{friendUserId}")
    @Operation(summary = "Remove a friend")
    public ResponseEntity<ApiResponse<Void>> removeFriend(@PathVariable String friendUserId) {
        friendService.removeFriend(friendUserId);
        return ResponseEntity.ok(ApiResponse.success("Friend removed", null));
    }

    @GetMapping
    @Operation(summary = "List friends")
    public ResponseEntity<ApiResponse<PageResponse<FriendResponse>>> listFriends(
            @PageableDefault(size = 20, sort = "createdAt", direction = Sort.Direction.DESC) Pageable pageable) {
        return ResponseEntity.ok(ApiResponse.success(friendService.listFriends(pageable)));
    }

    @GetMapping("/search")
    @Operation(summary = "Search friends by display name")
    public ResponseEntity<ApiResponse<PageResponse<FriendResponse>>> searchFriends(
            @RequestParam String q,
            @PageableDefault(size = 20, sort = "friendDisplayName") Pageable pageable) {
        return ResponseEntity.ok(ApiResponse.success(friendService.searchFriends(q, pageable)));
    }

    @GetMapping("/requests/pending")
    @Operation(summary = "List pending friend requests")
    public ResponseEntity<ApiResponse<List<FriendRequestResponse>>> pendingRequests() {
        return ResponseEntity.ok(ApiResponse.success(friendService.listPendingRequests()));
    }

    @GetMapping("/mutual/{userId}")
    @Operation(summary = "Get mutual friend user ids (future-ready)")
    public ResponseEntity<ApiResponse<List<String>>> mutualFriends(@PathVariable String userId) {
        return ResponseEntity.ok(ApiResponse.success(friendService.getMutualFriendIds(userId)));
    }
}

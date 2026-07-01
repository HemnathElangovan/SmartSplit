package com.smartsplit.friend.service;

import com.smartsplit.common.dto.PageResponse;
import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.common.exception.ErrorCode;
import com.smartsplit.common.security.SecurityUtils;
import com.smartsplit.friend.dto.request.AcceptFriendRequest;
import com.smartsplit.friend.dto.request.CreateFriendRequest;
import com.smartsplit.friend.dto.response.FriendRequestResponse;
import com.smartsplit.friend.dto.response.FriendResponse;
import com.smartsplit.friend.entity.FriendRelationship;
import com.smartsplit.friend.entity.FriendRequest;
import com.smartsplit.friend.entity.FriendRequestStatus;
import com.smartsplit.friend.mapper.FriendMapper;
import com.smartsplit.friend.repository.FriendRelationshipRepository;
import com.smartsplit.friend.repository.FriendRequestRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class FriendService {

    private final FriendRequestRepository friendRequestRepository;
    private final FriendRelationshipRepository friendRelationshipRepository;
    private final FriendMapper friendMapper;

    @Transactional
    public FriendRequestResponse sendRequest(CreateFriendRequest request) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        if (currentUserId.equals(request.getFriendUserId())) {
            throw new BusinessException(
                    ErrorCode.CANNOT_FRIEND_SELF, "You cannot send a friend request to yourself.");
        }
        if (friendRelationshipRepository.existsByUserIdAndFriendUserId(currentUserId, request.getFriendUserId())) {
            throw new BusinessException(
                    ErrorCode.FRIEND_ALREADY_EXISTS, "You are already friends with this user.");
        }
        if (friendRequestRepository.existsBySenderIdAndReceiverIdAndStatus(
                currentUserId, request.getFriendUserId(), FriendRequestStatus.PENDING)) {
            throw new BusinessException(
                    ErrorCode.FRIEND_REQUEST_EXISTS,
                    "You already have a pending friend request to this user.");
        }
        if (friendRequestRepository.existsBySenderIdAndReceiverIdAndStatus(
                request.getFriendUserId(), currentUserId, FriendRequestStatus.PENDING)) {
            throw new BusinessException(
                    ErrorCode.FRIEND_REQUEST_ALREADY_RECEIVED,
                    "This user has already sent you a friend request. Check your pending requests.");
        }

        FriendRequest friendRequest = FriendRequest.builder()
                .senderId(currentUserId)
                .receiverId(request.getFriendUserId())
                .message(request.getMessage())
                .status(FriendRequestStatus.PENDING)
                .build();
        friendRequest = friendRequestRepository.save(friendRequest);

        FriendRequestResponse response = friendMapper.toRequestResponse(friendRequest);
        response.setSenderDisplayName(request.getFriendDisplayName());
        return response;
    }

    @Transactional
    public FriendResponse acceptRequest(String requestId, AcceptFriendRequest request) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        FriendRequest friendRequest = friendRequestRepository.findByIdAndReceiverId(requestId, currentUserId)
                .orElseThrow(() -> new BusinessException(ErrorCode.FRIEND_REQUEST_NOT_FOUND));

        if (friendRequest.getStatus() != FriendRequestStatus.PENDING) {
            throw new BusinessException(ErrorCode.CONFLICT, "Friend request is not pending");
        }

        friendRequest.setStatus(FriendRequestStatus.ACCEPTED);
        friendRequestRepository.save(friendRequest);

        createBidirectionalFriendship(
                currentUserId,
                friendRequest.getSenderId(),
                request.getSenderDisplayName(),
                request.getSenderEmail(),
                request.getSenderAvatarUrl(),
                request.getMyDisplayName(),
                request.getMyEmail(),
                request.getMyAvatarUrl());

        return friendMapper.toFriendResponse(
                friendRelationshipRepository
                        .findByUserIdAndFriendUserId(currentUserId, friendRequest.getSenderId())
                        .orElseThrow());
    }

    @Transactional
    public FriendRequestResponse rejectRequest(String requestId) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        FriendRequest friendRequest = friendRequestRepository.findByIdAndReceiverId(requestId, currentUserId)
                .orElseThrow(() -> new BusinessException(ErrorCode.FRIEND_REQUEST_NOT_FOUND));

        if (friendRequest.getStatus() != FriendRequestStatus.PENDING) {
            throw new BusinessException(ErrorCode.CONFLICT, "Friend request is not pending");
        }

        friendRequest.setStatus(FriendRequestStatus.REJECTED);
        friendRequestRepository.save(friendRequest);
        return friendMapper.toRequestResponse(friendRequest);
    }

    @Transactional
    public void removeFriend(String friendUserId) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        if (!friendRelationshipRepository.existsByUserIdAndFriendUserId(currentUserId, friendUserId)) {
            throw new BusinessException(ErrorCode.FRIEND_NOT_FOUND);
        }
        friendRelationshipRepository.deleteByUserIdAndFriendUserId(currentUserId, friendUserId);
        friendRelationshipRepository.deleteByUserIdAndFriendUserId(friendUserId, currentUserId);
    }

    @Transactional(readOnly = true)
    public PageResponse<FriendResponse> listFriends(Pageable pageable) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        Page<FriendResponse> page = friendRelationshipRepository.findByUserId(currentUserId, pageable)
                .map(friendMapper::toFriendResponse);
        return PageResponse.from(page);
    }

    @Transactional(readOnly = true)
    public PageResponse<FriendResponse> searchFriends(String query, Pageable pageable) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        Page<FriendResponse> page = friendRelationshipRepository
                .findByUserIdAndFriendDisplayNameContainingIgnoreCase(currentUserId, query, pageable)
                .map(friendMapper::toFriendResponse);
        return PageResponse.from(page);
    }

    @Transactional(readOnly = true)
    public List<FriendRequestResponse> listPendingRequests() {
        String currentUserId = SecurityUtils.getCurrentUserId();
        return friendRequestRepository.findByReceiverIdAndStatus(currentUserId, FriendRequestStatus.PENDING)
                .stream()
                .map(friendMapper::toRequestResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<String> getMutualFriendIds(String otherUserId) {
        String currentUserId = SecurityUtils.getCurrentUserId();
        List<String> myFriends = friendRelationshipRepository.findByUserId(currentUserId, Pageable.unpaged())
                .map(FriendRelationship::getFriendUserId)
                .toList();
        return friendRelationshipRepository.findByUserId(otherUserId, Pageable.unpaged())
                .map(FriendRelationship::getFriendUserId)
                .filter(myFriends::contains)
                .toList();
    }

    private void createBidirectionalFriendship(
            String userA,
            String userB,
            String displayNameForB,
            String emailForB,
            String avatarForB,
            String displayNameForA,
            String emailForA,
            String avatarForA) {
        if (friendRelationshipRepository.existsByUserIdAndFriendUserId(userA, userB)) {
            return;
        }
        friendRelationshipRepository.save(FriendRelationship.builder()
                .userId(userA)
                .friendUserId(userB)
                .friendDisplayName(displayNameForB)
                .friendEmail(emailForB)
                .friendAvatarUrl(avatarForB)
                .build());
        friendRelationshipRepository.save(FriendRelationship.builder()
                .userId(userB)
                .friendUserId(userA)
                .friendDisplayName(displayNameForA)
                .friendEmail(emailForA)
                .friendAvatarUrl(avatarForA)
                .build());
    }
}

package com.smartsplit.friend.repository;

import com.smartsplit.friend.entity.FriendRequest;
import com.smartsplit.friend.entity.FriendRequestStatus;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface FriendRequestRepository extends JpaRepository<FriendRequest, String> {

    Optional<FriendRequest> findByIdAndReceiverId(String id, String receiverId);

    Optional<FriendRequest> findBySenderIdAndReceiverId(String senderId, String receiverId);

    List<FriendRequest> findByReceiverIdAndStatus(String receiverId, FriendRequestStatus status);

    List<FriendRequest> findBySenderIdAndStatus(String senderId, FriendRequestStatus status);

    boolean existsBySenderIdAndReceiverIdAndStatus(
            String senderId, String receiverId, FriendRequestStatus status);
}

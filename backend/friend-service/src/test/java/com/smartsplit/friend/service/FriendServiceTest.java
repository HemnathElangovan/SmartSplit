package com.smartsplit.friend.service;

import com.smartsplit.friend.dto.request.CreateFriendRequest;
import com.smartsplit.friend.entity.FriendRequestStatus;
import com.smartsplit.friend.mapper.FriendMapperImpl;
import com.smartsplit.friend.repository.FriendRelationshipRepository;
import com.smartsplit.friend.repository.FriendRequestRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class FriendServiceTest {

    @Mock
    private FriendRequestRepository friendRequestRepository;
    @Mock
    private FriendRelationshipRepository friendRelationshipRepository;

    private FriendService friendService;

    @BeforeEach
    void setUp() {
        friendService = new FriendService(
                friendRequestRepository, friendRelationshipRepository, new FriendMapperImpl());
        SecurityContextHolder.getContext().setAuthentication(
                new UsernamePasswordAuthenticationToken("user-1", null));
    }

    @Test
    void sendRequest_shouldCreatePendingRequest() {
        CreateFriendRequest request = new CreateFriendRequest();
        request.setFriendUserId("user-2");
        request.setFriendDisplayName("Friend Two");

        when(friendRelationshipRepository.existsByUserIdAndFriendUserId("user-1", "user-2")).thenReturn(false);
        when(friendRequestRepository.existsBySenderIdAndReceiverIdAndStatus(
                "user-1", "user-2", FriendRequestStatus.PENDING)).thenReturn(false);
        when(friendRequestRepository.save(any())).thenAnswer(inv -> {
            var entity = inv.getArgument(0, com.smartsplit.friend.entity.FriendRequest.class);
            entity.setId("req-1");
            return entity;
        });

        var response = friendService.sendRequest(request);
        assertThat(response.getId()).isEqualTo("req-1");
        assertThat(response.getReceiverId()).isEqualTo("user-2");
    }
}

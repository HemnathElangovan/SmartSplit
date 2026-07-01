package com.smartsplit.friend.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.Instant;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class FriendRequestResponse {

    private String id;
    private String senderId;
    private String receiverId;
    private String senderDisplayName;
    private String senderEmail;
    private String senderAvatarUrl;
    private String status;
    private String message;
    private Instant createdAt;
}

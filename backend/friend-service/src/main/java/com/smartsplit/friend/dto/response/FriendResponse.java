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
public class FriendResponse {

    private String id;
    private String friendUserId;
    private String displayName;
    private String email;
    private String avatarUrl;
    private Instant friendsSince;
}

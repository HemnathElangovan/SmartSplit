package com.smartsplit.group.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.Instant;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class GroupMemberResponse {

    private String id;
    private String userId;
    private String displayName;
    private String email;
    private String avatarUrl;
    private String role;
    private Instant joinedAt;
}

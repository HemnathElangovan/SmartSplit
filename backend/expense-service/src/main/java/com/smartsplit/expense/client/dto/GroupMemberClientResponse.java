package com.smartsplit.expense.client.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import lombok.Data;

import java.time.Instant;

@Data
@JsonIgnoreProperties(ignoreUnknown = true)
public class GroupMemberClientResponse {

    private String id;
    private String userId;
    private String displayName;
    private String email;
    private String avatarUrl;
    private String role;
    private Instant joinedAt;
}

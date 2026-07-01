package com.smartsplit.group.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.Instant;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class GroupDetailResponse {

    private String id;
    private String name;
    private String description;
    private String inviteCode;
    private String defaultCurrency;
    private boolean simplifyDebts;
    private boolean allowMemberInvites;
    private String createdBy;
    private long memberCount;
    private String myRole;
    private Instant createdAt;
    private Instant updatedAt;
    private List<GroupMemberResponse> members;
}

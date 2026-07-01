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
public class GroupResponse {

    private String id;
    private String name;
    private String description;
    private String inviteCode;
    private String defaultCurrency;
    private boolean simplifyDebts;
    private boolean allowMemberInvites;
    private long memberCount;
    private String myRole;
    private Instant createdAt;
}

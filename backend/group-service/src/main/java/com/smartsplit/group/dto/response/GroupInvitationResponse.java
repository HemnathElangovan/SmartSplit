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
public class GroupInvitationResponse {

    private String id;
    private String groupId;
    private String groupName;
    private String inviterId;
    private String inviteeId;
    private String inviteeDisplayName;
    private String inviteeEmail;
    private String status;
    private String message;
    private Instant createdAt;
}

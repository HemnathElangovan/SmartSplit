package com.smartsplit.group.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class InviteMemberRequest {

    @NotBlank
    @Size(max = 36)
    private String userId;

    @NotBlank
    @Size(max = 100)
    private String displayName;

    @Size(max = 255)
    private String email;

    @Size(max = 500)
    private String avatarUrl;

    @Size(max = 500)
    private String message;
}

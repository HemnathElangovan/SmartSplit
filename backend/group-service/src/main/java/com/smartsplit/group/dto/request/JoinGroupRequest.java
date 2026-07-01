package com.smartsplit.group.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class JoinGroupRequest {

    @NotBlank
    @Size(max = 20)
    private String inviteCode;

    @NotBlank
    @Size(max = 100)
    private String displayName;

    @Size(max = 255)
    private String email;

    @Size(max = 500)
    private String avatarUrl;
}

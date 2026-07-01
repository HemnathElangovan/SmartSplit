package com.smartsplit.friend.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class AcceptFriendRequest {

    @NotBlank
    @Size(max = 100)
    private String senderDisplayName;

    private String senderEmail;

    @Size(max = 500)
    private String senderAvatarUrl;

    @NotBlank
    @Size(max = 100)
    private String myDisplayName;

    private String myEmail;

    @Size(max = 500)
    private String myAvatarUrl;
}

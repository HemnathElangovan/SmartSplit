package com.smartsplit.friend.dto.request;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class CreateFriendRequest {

    @NotBlank(message = "Friend user id is required")
    private String friendUserId;

    @Size(max = 500, message = "Message must not exceed 500 characters")
    private String message;

    @NotBlank(message = "Friend display name is required")
    @Size(max = 100)
    private String friendDisplayName;

    @Email
    private String friendEmail;

    @Size(max = 500)
    private String friendAvatarUrl;
}

package com.smartsplit.auth.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserSearchResponse {

    private String id;
    private String username;
    private String displayName;
    private String email;
    private String phone;
    private String avatarUrl;
}

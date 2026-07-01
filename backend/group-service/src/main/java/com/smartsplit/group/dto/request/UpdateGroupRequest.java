package com.smartsplit.group.dto.request;

import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class UpdateGroupRequest {

    @Size(max = 100)
    private String name;

    @Size(max = 500)
    private String description;

    @Size(min = 3, max = 3)
    private String defaultCurrency;

    private Boolean simplifyDebts;

    private Boolean allowMemberInvites;
}

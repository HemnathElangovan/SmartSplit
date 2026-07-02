package com.smartsplit.expense.client;

import com.smartsplit.common.dto.ApiResponse;
import com.smartsplit.expense.client.dto.GroupMemberClientResponse;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

import java.util.List;

@FeignClient(
        name = "group-member-client",
        url = "${smartsplit.group-service.url}",
        configuration = GroupMemberClientConfig.class)
public interface GroupMemberClient {

    @GetMapping("/api/v1/groups/{groupId}/members")
    ApiResponse<List<GroupMemberClientResponse>> listMembers(@PathVariable("groupId") String groupId);
}

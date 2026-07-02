package com.smartsplit.settlement.client;

import com.smartsplit.common.dto.ApiResponse;
import com.smartsplit.settlement.client.dto.ApplySettlementClientRequest;
import com.smartsplit.settlement.client.dto.GroupBalanceClientResponse;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;

/**
 * Feign client for reading and applying balances in the expense service.
 */
@FeignClient(
        name = "expense-balance-client",
        url = "${smartsplit.expense-service.url}",
        configuration = ExpenseBalanceClientConfig.class)
public interface ExpenseBalanceClient {

    /**
     * Fetches the current group balance ledger.
     *
     * @param groupId group identifier
     * @return wrapped group balance response
     */
    @GetMapping("/api/v1/balances/groups/{groupId}")
    ApiResponse<GroupBalanceClientResponse> getGroupBalance(@PathVariable("groupId") String groupId);

    /**
     * Applies a confirmed settlement to group, friend, and personal balances.
     *
     * @param groupId group identifier
     * @param request settlement payments to apply
     * @return empty success response
     */
    @PostMapping("/api/v1/balances/groups/{groupId}/apply-settlement")
    ApiResponse<Void> applySettlement(
            @PathVariable("groupId") String groupId,
            @RequestBody ApplySettlementClientRequest request);
}

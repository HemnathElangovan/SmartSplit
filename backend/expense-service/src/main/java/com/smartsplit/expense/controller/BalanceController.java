package com.smartsplit.expense.controller;

import com.smartsplit.common.dto.ApiResponse;
import com.smartsplit.common.security.SecurityUtils;
import com.smartsplit.expense.dto.request.ApplySettlementRequest;
import com.smartsplit.expense.dto.response.FriendBalanceResponse;
import com.smartsplit.expense.dto.response.GroupBalanceResponse;
import com.smartsplit.expense.dto.response.PersonalBalanceResponse;
import com.smartsplit.expense.service.BalanceService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/balances")
@RequiredArgsConstructor
@Tag(name = "Balances", description = "Friend, group, and personal balance APIs")
public class BalanceController {

    private final BalanceService balanceService;

    @GetMapping("/personal")
    @Operation(summary = "Get personal balance summary")
    public ResponseEntity<ApiResponse<PersonalBalanceResponse>> getPersonalBalance() {
        String userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.success(balanceService.getPersonalBalance(userId)));
    }

    @GetMapping("/friends")
    @Operation(summary = "List friend balances")
    public ResponseEntity<ApiResponse<List<FriendBalanceResponse>>> getFriendBalances() {
        String userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.success(balanceService.getFriendBalances(userId)));
    }

    @GetMapping("/friends/{friendUserId}")
    @Operation(summary = "Get balance with a specific friend")
    public ResponseEntity<ApiResponse<FriendBalanceResponse>> getFriendBalance(
            @PathVariable String friendUserId) {
        String userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.success(balanceService.getFriendBalance(userId, friendUserId)));
    }

    @GetMapping("/groups/{groupId}")
    @Operation(summary = "Get group balance ledger")
    public ResponseEntity<ApiResponse<GroupBalanceResponse>> getGroupBalance(@PathVariable String groupId) {
        String userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.success(balanceService.getGroupBalance(groupId, userId)));
    }

    @PostMapping("/groups/{groupId}/apply-settlement")
    @Operation(summary = "Apply a confirmed settlement to group balances")
    public ResponseEntity<ApiResponse<Void>> applySettlement(
            @PathVariable String groupId,
            @Valid @RequestBody ApplySettlementRequest request) {
        balanceService.applySettlement(groupId, request);
        return ResponseEntity.ok(ApiResponse.success("Settlement applied", null));
    }
}

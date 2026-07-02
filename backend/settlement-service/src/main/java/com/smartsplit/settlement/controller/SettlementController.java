package com.smartsplit.settlement.controller;

import com.smartsplit.common.dto.ApiResponse;
import com.smartsplit.common.security.SecurityUtils;
import com.smartsplit.settlement.dto.request.SettlementPreviewRequest;
import com.smartsplit.settlement.dto.request.SettlementRequest;
import com.smartsplit.settlement.dto.response.CurrentSettlementResponse;
import com.smartsplit.settlement.dto.response.SettlementHistoryResponse;
import com.smartsplit.settlement.dto.response.SettlementPreviewResponse;
import com.smartsplit.settlement.dto.response.SettlementSummaryResponse;
import com.smartsplit.settlement.service.SettlementService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * REST controller exposing settlement lifecycle APIs.
 */
@RestController
@RequestMapping("/api/v1/settlements")
@RequiredArgsConstructor
@Tag(name = "Settlements", description = "Group settlement optimization and lifecycle APIs")
public class SettlementController {

    private final SettlementService settlementService;

    @GetMapping("/group/{groupId}")
    @Operation(summary = "Get current settlements and outstanding balances for a group")
    public ResponseEntity<ApiResponse<CurrentSettlementResponse>> getCurrentSettlement(
            @PathVariable String groupId) {
        String userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.success(settlementService.getCurrentSettlement(groupId, userId)));
    }

    @GetMapping("/history/{groupId}")
    @Operation(summary = "Get settlement optimization history for a group")
    public ResponseEntity<ApiResponse<List<SettlementHistoryResponse>>> getSettlementHistory(
            @PathVariable String groupId) {
        return ResponseEntity.ok(ApiResponse.success(settlementService.getSettlementHistory(groupId)));
    }

    @PostMapping("/preview")
    @Operation(summary = "Preview optimized settlement instructions without persisting")
    public ResponseEntity<ApiResponse<SettlementPreviewResponse>> previewSettlement(
            @Valid @RequestBody SettlementPreviewRequest request) {
        String userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.success(settlementService.previewSettlement(request, userId)));
    }

    @PostMapping("/create")
    @Operation(summary = "Create a settlement and persist payment instructions")
    public ResponseEntity<ApiResponse<SettlementSummaryResponse>> createSettlement(
            @Valid @RequestBody SettlementRequest request) {
        String userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Settlement created", settlementService.createSettlement(request, userId)));
    }

    @PostMapping("/{id}/confirm")
    @Operation(summary = "Confirm a settlement and apply balance updates")
    public ResponseEntity<ApiResponse<SettlementSummaryResponse>> confirmSettlement(@PathVariable String id) {
        String userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.success(
                "Settlement confirmed", settlementService.confirmSettlement(id, userId)));
    }

    @PostMapping("/{id}/cancel")
    @Operation(summary = "Cancel a pending settlement")
    public ResponseEntity<ApiResponse<SettlementSummaryResponse>> cancelSettlement(@PathVariable String id) {
        String userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.success(
                "Settlement cancelled", settlementService.cancelSettlement(id, userId)));
    }
}

package com.smartsplit.payment.controller;

import com.smartsplit.common.dto.ApiResponse;
import com.smartsplit.common.security.SecurityUtils;
import com.smartsplit.payment.dto.request.CancelPaymentRequest;
import com.smartsplit.payment.dto.request.CompletePaymentRequest;
import com.smartsplit.payment.dto.request.CreatePaymentRequest;
import com.smartsplit.payment.dto.response.FinancialHistoryResponse;
import com.smartsplit.payment.dto.response.PaymentDetailResponse;
import com.smartsplit.payment.dto.response.PaymentResponse;
import com.smartsplit.payment.entity.PaymentStatus;
import com.smartsplit.payment.service.PaymentService;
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
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * REST controller for payment lifecycle and financial history APIs.
 */
@RestController
@RequestMapping("/api/v1/payments")
@RequiredArgsConstructor
@Tag(name = "Payments", description = "Financial payment engine APIs")
public class PaymentController {

    private final PaymentService paymentService;

    @GetMapping
    @Operation(summary = "List payments for the authenticated user")
    public ResponseEntity<ApiResponse<List<PaymentResponse>>> listPayments(
            @RequestParam(required = false) PaymentStatus status) {
        String userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.success(paymentService.listPayments(userId, status)));
    }

    @GetMapping("/history")
    @Operation(summary = "Get payment history and ledger entries")
    public ResponseEntity<ApiResponse<FinancialHistoryResponse>> getFinancialHistory() {
        String userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.success(paymentService.getFinancialHistory(userId)));
    }

    @GetMapping("/{id}")
    @Operation(summary = "Get payment details including receipt and audit trail")
    public ResponseEntity<ApiResponse<PaymentDetailResponse>> getPayment(@PathVariable String id) {
        String userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.success(paymentService.getPayment(id, userId)));
    }

    @PostMapping
    @Operation(summary = "Initiate a new payment")
    public ResponseEntity<ApiResponse<PaymentResponse>> createPayment(
            @Valid @RequestBody CreatePaymentRequest request) {
        String userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Payment initiated", paymentService.createPayment(request, userId)));
    }

    @PostMapping("/{id}/complete")
    @Operation(summary = "Complete a pending or partial payment")
    public ResponseEntity<ApiResponse<PaymentResponse>> completePayment(
            @PathVariable String id,
            @Valid @RequestBody(required = false) CompletePaymentRequest request) {
        String userId = SecurityUtils.getCurrentUserId();
        CompletePaymentRequest body = request != null ? request : new CompletePaymentRequest();
        return ResponseEntity.ok(ApiResponse.success(
                "Payment completed", paymentService.completePayment(id, body, userId)));
    }

    @PostMapping("/{id}/cancel")
    @Operation(summary = "Cancel a pending or partial payment")
    public ResponseEntity<ApiResponse<PaymentResponse>> cancelPayment(
            @PathVariable String id,
            @RequestBody(required = false) CancelPaymentRequest request) {
        String userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.success(
                "Payment cancelled", paymentService.cancelPayment(id, request, userId)));
    }
}

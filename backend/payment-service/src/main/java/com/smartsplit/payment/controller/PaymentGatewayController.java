package com.smartsplit.payment.controller;

import com.smartsplit.common.dto.ApiResponse;
import com.smartsplit.common.security.SecurityUtils;
import com.smartsplit.payment.dto.request.GatewayCallbackRequest;
import com.smartsplit.payment.dto.request.GatewayInitiateRequest;
import com.smartsplit.payment.dto.response.GatewayPaymentResponse;
import com.smartsplit.payment.dto.response.PaymentResponse;
import com.smartsplit.payment.service.PaymentGatewayService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * REST controller for payment gateway initiation and callback handling.
 */
@RestController
@RequestMapping("/api/v1/payments")
@RequiredArgsConstructor
@Tag(name = "Payment Gateway", description = "Payment gateway strategy APIs")
public class PaymentGatewayController {

    private final PaymentGatewayService paymentGatewayService;

    @PostMapping("/{id}/gateway/initiate")
    @Operation(summary = "Initiate a payment through a gateway (UPI intent URI)")
    public ResponseEntity<ApiResponse<GatewayPaymentResponse>> initiateGateway(
            @PathVariable String id,
            @Valid @RequestBody GatewayInitiateRequest request) {
        String userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.success(
                "Gateway payment initiated",
                paymentGatewayService.initiateGateway(id, request, userId)));
    }

    @PostMapping("/{id}/gateway/callback")
    @Operation(summary = "Handle gateway return status and update ledger, audit, and receipt")
    public ResponseEntity<ApiResponse<PaymentResponse>> handleGatewayCallback(
            @PathVariable String id,
            @Valid @RequestBody GatewayCallbackRequest request) {
        String userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.success(
                "Gateway callback processed",
                paymentGatewayService.handleGatewayCallback(id, request, userId)));
    }
}

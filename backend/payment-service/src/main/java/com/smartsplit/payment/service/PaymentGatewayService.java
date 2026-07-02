package com.smartsplit.payment.service;

import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.common.exception.ErrorCode;
import com.smartsplit.payment.dto.request.GatewayCallbackRequest;
import com.smartsplit.payment.dto.request.GatewayInitiateRequest;
import com.smartsplit.payment.dto.response.GatewayPaymentResponse;
import com.smartsplit.payment.dto.response.PaymentResponse;
import com.smartsplit.payment.entity.Payment;
import com.smartsplit.payment.entity.PaymentMethod;
import com.smartsplit.payment.entity.PaymentStatus;
import com.smartsplit.payment.gateway.GatewayCallbackContext;
import com.smartsplit.payment.gateway.GatewayCallbackResult;
import com.smartsplit.payment.gateway.GatewayInitiationContext;
import com.smartsplit.payment.gateway.GatewayInitiationResult;
import com.smartsplit.payment.gateway.GatewayReturnStatus;
import com.smartsplit.payment.gateway.PaymentGateway;
import com.smartsplit.payment.gateway.PaymentGatewayFactory;
import com.smartsplit.payment.gateway.PaymentGatewayType;
import com.smartsplit.payment.mapper.PaymentMapper;
import com.smartsplit.payment.repository.PaymentRepository;
import com.smartsplit.payment.util.PaymentUtils;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Orchestrates payment gateway strategies and applies financial side-effects.
 */
@Service
@RequiredArgsConstructor
public class PaymentGatewayService {

    private final PaymentRepository paymentRepository;
    private final PaymentGatewayFactory gatewayFactory;
    private final PaymentFinancialRecorder financialRecorder;
    private final PaymentMapper paymentMapper;

    /**
     * Initiates a payment through the selected gateway strategy.
     *
     * @param paymentId payment identifier
     * @param request   gateway initiation request
     * @param userId    authenticated user id
     * @return gateway initiation response with intent URI
     */
    @Transactional
    public GatewayPaymentResponse initiateGateway(
            String paymentId, GatewayInitiateRequest request, String userId) {
        Payment payment = findOwnedPayment(paymentId, userId);
        ensureGatewayInitiable(payment);

        PaymentGateway gateway = gatewayFactory.getGateway(request.getGatewayType());
        GatewayInitiationResult result = invokeInitiate(gateway, payment, request);

        payment.setGatewayType(request.getGatewayType());
        payment.setTransactionReference(result.getTransactionReference());
        payment.setUpiIntentUri(result.getUpiIntentUri());
        payment.setPayerVpa(request.getPayerVpa());
        payment.setReceiverVpa(request.getReceiverVpa());
        if (request.getGatewayType() == PaymentGatewayType.UPI) {
            payment.setPaymentMethod(PaymentMethod.UPI);
        }

        Payment saved = paymentRepository.save(payment);
        return GatewayPaymentResponse.builder()
                .payment(paymentMapper.toResponse(saved))
                .gatewayType(result.getGatewayType())
                .returnStatus(result.getStatus())
                .transactionReference(result.getTransactionReference())
                .upiIntentUri(result.getUpiIntentUri())
                .message(result.getMessage())
                .build();
    }

    /**
     * Handles a gateway return/callback and updates payment, ledger, audit, and receipt.
     *
     * @param paymentId payment identifier
     * @param request   callback request
     * @param userId    authenticated user id
     * @return updated payment
     */
    @Transactional
    public PaymentResponse handleGatewayCallback(
            String paymentId, GatewayCallbackRequest request, String userId) {
        Payment payment = findOwnedPayment(paymentId, userId);
        validateCallback(payment, request);

        PaymentGateway gateway = gatewayFactory.getGateway(request.getGatewayType());
        GatewayCallbackResult callbackResult = invokeCallback(gateway, payment, request);

        if (request.getTransactionReference() != null) {
            payment.setTransactionReference(request.getTransactionReference());
        }

        switch (callbackResult.getReturnStatus()) {
            case PENDING -> {
                // No status change; transaction reference already stored
            }
            case SUCCESS -> financialRecorder.applySuccessfulCompletion(
                    payment, userId, request.getAfterBalance(), request.getNote());
            case CANCELLED -> financialRecorder.applyCancellation(payment, userId, request.getNote());
            case FAILED -> financialRecorder.applyFailure(payment, userId, request.getNote());
        }

        Payment saved = paymentRepository.save(payment);
        return paymentMapper.toResponse(saved);
    }

    private GatewayInitiationResult invokeInitiate(
            PaymentGateway gateway, Payment payment, GatewayInitiateRequest request) {
        try {
            return gateway.initiate(GatewayInitiationContext.builder()
                    .payment(payment)
                    .payerVpa(request.getPayerVpa())
                    .receiverVpa(request.getReceiverVpa())
                    .payeeName(request.getPayeeName())
                    .transactionReference(payment.getTransactionReference())
                    .build());
        } catch (UnsupportedOperationException ex) {
            throw new BusinessException(ErrorCode.PAYMENT_GATEWAY_UNSUPPORTED);
        }
    }

    private GatewayCallbackResult invokeCallback(
            PaymentGateway gateway, Payment payment, GatewayCallbackRequest request) {
        try {
            return gateway.handleCallback(GatewayCallbackContext.builder()
                    .payment(payment)
                    .returnStatus(request.getReturnStatus())
                    .transactionReference(request.getTransactionReference())
                    .gatewayReference(request.getGatewayReference())
                    .afterBalance(request.getAfterBalance())
                    .note(request.getNote())
                    .build());
        } catch (UnsupportedOperationException ex) {
            throw new BusinessException(ErrorCode.PAYMENT_GATEWAY_UNSUPPORTED);
        }
    }

    private void validateCallback(Payment payment, GatewayCallbackRequest request) {
        if (payment.getGatewayType() != null && payment.getGatewayType() != request.getGatewayType()) {
            throw new BusinessException(ErrorCode.PAYMENT_GATEWAY_CALLBACK_INVALID);
        }
        if (payment.getTransactionReference() != null
                && request.getTransactionReference() != null
                && !payment.getTransactionReference().equals(request.getTransactionReference())) {
            throw new BusinessException(ErrorCode.PAYMENT_GATEWAY_CALLBACK_INVALID);
        }
        if (payment.getStatus() == PaymentStatus.PAID && request.getReturnStatus() == GatewayReturnStatus.SUCCESS) {
            throw new BusinessException(ErrorCode.PAYMENT_ALREADY_COMPLETED);
        }
    }

    private void ensureGatewayInitiable(Payment payment) {
        if (PaymentUtils.isExpired(payment.getExpiresAt())) {
            payment.setStatus(PaymentStatus.EXPIRED);
            paymentRepository.save(payment);
            throw new BusinessException(ErrorCode.PAYMENT_EXPIRED);
        }
        if (payment.getStatus() == PaymentStatus.PAID) {
            throw new BusinessException(ErrorCode.PAYMENT_ALREADY_COMPLETED);
        }
        if (payment.getStatus() == PaymentStatus.CANCELLED) {
            throw new BusinessException(ErrorCode.PAYMENT_ALREADY_CANCELLED);
        }
    }

    private Payment findOwnedPayment(String paymentId, String userId) {
        return paymentRepository.findByIdAndCreatedBy(paymentId, userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.PAYMENT_NOT_FOUND));
    }
}

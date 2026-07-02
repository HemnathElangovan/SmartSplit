package com.smartsplit.payment.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.smartsplit.common.security.GatewayUserContextFilter;
import com.smartsplit.payment.gateway.GatewayReturnStatus;
import com.smartsplit.payment.gateway.PaymentGatewayType;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * Integration tests for payment gateway REST APIs.
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class PaymentGatewayControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    void upiGatewayInitiateAndSuccessCallbackFlow() throws Exception {
        String createResponse = mockMvc.perform(post("/api/v1/payments")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "receiverId": "user-2",
                                  "amount": 99.00,
                                  "paymentMethod": "MANUAL",
                                  "currency": "INR"
                                }
                                """))
                .andExpect(status().isCreated())
                .andReturn()
                .getResponse()
                .getContentAsString();

        String paymentId = objectMapper.readTree(createResponse).path("data").path("id").asText();

        String initiateResponse = mockMvc.perform(post("/api/v1/payments/" + paymentId + "/gateway/initiate")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(java.util.Map.of(
                                "gatewayType", PaymentGatewayType.UPI.name(),
                                "receiverVpa", "merchant@upi",
                                "payeeName", "Merchant"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.upiIntentUri").value(org.hamcrest.Matchers.startsWith("upi://pay?")))
                .andExpect(jsonPath("$.data.returnStatus").value("PENDING"))
                .andReturn()
                .getResponse()
                .getContentAsString();

        String transactionRef = objectMapper.readTree(initiateResponse)
                .path("data").path("transactionReference").asText();

        mockMvc.perform(post("/api/v1/payments/" + paymentId + "/gateway/callback")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(java.util.Map.of(
                                "gatewayType", PaymentGatewayType.UPI.name(),
                                "returnStatus", GatewayReturnStatus.SUCCESS.name(),
                                "transactionReference", transactionRef,
                                "afterBalance", 0))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("PAID"));
    }
}

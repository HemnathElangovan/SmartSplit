package com.smartsplit.payment.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.smartsplit.common.security.GatewayUserContextFilter;
import com.smartsplit.payment.entity.PaymentMethod;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * Controller tests for payment REST APIs.
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class PaymentControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    void createCompleteAndFetchPaymentFlow() throws Exception {
        String createResponse = mockMvc.perform(post("/api/v1/payments")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(java.util.Map.of(
                                "receiverId", "user-2",
                                "amount", 120.00,
                                "paymentMethod", PaymentMethod.MANUAL.name()))))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.status").value("PENDING"))
                .andReturn()
                .getResponse()
                .getContentAsString();

        String paymentId = objectMapper.readTree(createResponse).path("data").path("id").asText();

        mockMvc.perform(post("/api/v1/payments/" + paymentId + "/complete")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("PAID"));

        mockMvc.perform(get("/api/v1/payments/" + paymentId)
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.receipt.receiptNumber").exists());

        mockMvc.perform(get("/api/v1/payments/history")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.ledgerEntries").isArray());
    }

    @Test
    void cancelPaymentFlow() throws Exception {
        String createResponse = mockMvc.perform(post("/api/v1/payments")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "receiverId": "user-2",
                                  "amount": 30.00,
                                  "paymentMethod": "CASH"
                                }
                                """))
                .andExpect(status().isCreated())
                .andReturn()
                .getResponse()
                .getContentAsString();

        String paymentId = objectMapper.readTree(createResponse).path("data").path("id").asText();

        mockMvc.perform(post("/api/v1/payments/" + paymentId + "/cancel")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("CANCELLED"));
    }
}

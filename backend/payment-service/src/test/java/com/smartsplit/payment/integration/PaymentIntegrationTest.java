package com.smartsplit.payment.integration;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.smartsplit.common.security.GatewayUserContextFilter;
import com.smartsplit.payment.repository.AuditLogRepository;
import com.smartsplit.payment.repository.LedgerEntryRepository;
import com.smartsplit.payment.repository.PaymentHistoryRepository;
import com.smartsplit.payment.repository.PaymentReceiptRepository;
import com.smartsplit.payment.repository.PaymentRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * End-to-end integration tests for the payment lifecycle.
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class PaymentIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private PaymentRepository paymentRepository;

    @Autowired
    private PaymentHistoryRepository paymentHistoryRepository;

    @Autowired
    private LedgerEntryRepository ledgerEntryRepository;

    @Autowired
    private AuditLogRepository auditLogRepository;

    @Autowired
    private PaymentReceiptRepository paymentReceiptRepository;

    @BeforeEach
    void cleanDatabase() {
        paymentReceiptRepository.deleteAll();
        auditLogRepository.deleteAll();
        ledgerEntryRepository.deleteAll();
        paymentHistoryRepository.deleteAll();
        paymentRepository.deleteAll();
    }

    @Test
    void fullPaymentLifecycleCreatesLedgerAuditAndReceipt() throws Exception {
        MvcResult createResult = mockMvc.perform(post("/api/v1/payments")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "receiverId": "user-2",
                                  "amount": 200.00,
                                  "paymentMethod": "BANK_TRANSFER",
                                  "settlementId": "settlement-1",
                                  "beforeBalance": 200.00
                                }
                                """))
                .andExpect(status().isCreated())
                .andReturn();

        String paymentId = objectMapper.readTree(createResult.getResponse().getContentAsString())
                .path("data").path("id").asText();

        mockMvc.perform(post("/api/v1/payments/" + paymentId + "/complete")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "afterBalance": 0.00
                                }
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("PAID"));

        assertThat(paymentRepository.findAll()).hasSize(1);
        assertThat(paymentHistoryRepository.findAll()).isNotEmpty();
        assertThat(ledgerEntryRepository.findAll()).isNotEmpty();
        assertThat(auditLogRepository.findAll()).isNotEmpty();
        assertThat(paymentReceiptRepository.findAll()).hasSize(1);
    }
}

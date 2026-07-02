package com.smartsplit.settlement.integration;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.smartsplit.common.dto.ApiResponse;
import com.smartsplit.common.security.GatewayUserContextFilter;
import com.smartsplit.settlement.client.ExpenseBalanceClient;
import com.smartsplit.settlement.client.dto.GroupBalanceClientResponse;
import com.smartsplit.settlement.client.dto.GroupBalanceEntryClientResponse;
import com.smartsplit.settlement.entity.SettlementAlgorithm;
import com.smartsplit.settlement.repository.SettlementHistoryRepository;
import com.smartsplit.settlement.repository.SettlementRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.math.BigDecimal;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * End-to-end integration tests for the settlement lifecycle.
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class SettlementIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private SettlementRepository settlementRepository;

    @Autowired
    private SettlementHistoryRepository settlementHistoryRepository;

    @MockBean
    private ExpenseBalanceClient expenseBalanceClient;

    @BeforeEach
    void cleanDatabase() {
        settlementHistoryRepository.deleteAll();
        settlementRepository.deleteAll();
        when(expenseBalanceClient.getGroupBalance("group-1"))
                .thenReturn(ApiResponse.success(sampleBalance()));
        when(expenseBalanceClient.applySettlement(eq("group-1"), any()))
                .thenReturn(ApiResponse.success("Settlement applied", null));
    }

    @Test
    void fullSettlementLifecyclePersistsHistory() throws Exception {
        MvcResult createResult = mockMvc.perform(post("/api/v1/settlements/create")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "groupId": "group-1",
                                  "algorithm": "MINIMUM_CASH_FLOW"
                                }
                                """))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.transactionCount").value(1))
                .andReturn();

        String settlementId = objectMapper.readTree(createResult.getResponse().getContentAsString())
                .path("data").path("id").asText();

        mockMvc.perform(post("/api/v1/settlements/" + settlementId + "/confirm")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("COMPLETED"));

        assertThat(settlementRepository.findAll()).hasSize(1);
        assertThat(settlementHistoryRepository.findAll()).hasSize(1);
    }

    @Test
    void cancelSettlementDoesNotCreateHistory() throws Exception {
        MvcResult createResult = mockMvc.perform(post("/api/v1/settlements/create")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "groupId": "group-1",
                                  "algorithm": "MINIMUM_CASH_FLOW"
                                }
                                """))
                .andExpect(status().isCreated())
                .andReturn();

        String settlementId = objectMapper.readTree(createResult.getResponse().getContentAsString())
                .path("data").path("id").asText();

        mockMvc.perform(post("/api/v1/settlements/" + settlementId + "/cancel")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("CANCELLED"));

        assertThat(settlementHistoryRepository.findAll()).isEmpty();
    }

    private GroupBalanceClientResponse sampleBalance() {
        return GroupBalanceClientResponse.builder()
                .groupId("group-1")
                .currency("USD")
                .netBalanceForCurrentUser(new BigDecimal("50.00"))
                .debts(List.of(GroupBalanceEntryClientResponse.builder()
                        .debtorId("user-2")
                        .creditorId("user-1")
                        .amount(new BigDecimal("50.00"))
                        .currency("USD")
                        .build()))
                .build();
    }
}

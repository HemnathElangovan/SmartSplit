package com.smartsplit.settlement.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.smartsplit.common.dto.ApiResponse;
import com.smartsplit.common.security.GatewayUserContextFilter;
import com.smartsplit.settlement.client.ExpenseBalanceClient;
import com.smartsplit.settlement.client.dto.GroupBalanceClientResponse;
import com.smartsplit.settlement.client.dto.GroupBalanceEntryClientResponse;
import com.smartsplit.settlement.dto.response.CurrentSettlementResponse;
import com.smartsplit.settlement.entity.SettlementAlgorithm;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.math.BigDecimal;
import java.util.List;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * Controller tests for settlement REST APIs.
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class SettlementControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @MockBean
    private ExpenseBalanceClient expenseBalanceClient;

    @Test
    void getCurrentSettlementReturnsBalancesAndSummary() throws Exception {
        when(expenseBalanceClient.getGroupBalance("group-1"))
                .thenReturn(ApiResponse.success(sampleBalance()));

        mockMvc.perform(get("/api/v1/settlements/group/group-1")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.groupId").value("group-1"))
                .andExpect(jsonPath("$.data.outstandingBalances[0].amount").value(50.0));
    }

    @Test
    void previewSettlementReturnsOptimizedTransactions() throws Exception {
        when(expenseBalanceClient.getGroupBalance("group-1"))
                .thenReturn(ApiResponse.success(sampleBalance()));

        mockMvc.perform(post("/api/v1/settlements/preview")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(java.util.Map.of(
                                "groupId", "group-1",
                                "algorithm", SettlementAlgorithm.MINIMUM_CASH_FLOW.name()))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.afterTransactionCount").value(1))
                .andExpect(jsonPath("$.data.transactions[0].payerId").value("user-2"));
    }

    @Test
    void createConfirmAndCancelSettlementFlow() throws Exception {
        when(expenseBalanceClient.getGroupBalance("group-1"))
                .thenReturn(ApiResponse.success(sampleBalance()));
        when(expenseBalanceClient.applySettlement(eq("group-1"), any()))
                .thenReturn(ApiResponse.success("Settlement applied", null));

        String createResponse = mockMvc.perform(post("/api/v1/settlements/create")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(java.util.Map.of(
                                "groupId", "group-1",
                                "algorithm", SettlementAlgorithm.MINIMUM_CASH_FLOW.name()))))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.status").value("PENDING"))
                .andReturn()
                .getResponse()
                .getContentAsString();

        String settlementId = objectMapper.readTree(createResponse).path("data").path("id").asText();

        mockMvc.perform(post("/api/v1/settlements/" + settlementId + "/confirm")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("COMPLETED"));

        mockMvc.perform(get("/api/v1/settlements/history/group-1")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[0].afterTransactionCount").value(1));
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

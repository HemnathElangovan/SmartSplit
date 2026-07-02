package com.smartsplit.expense.integration;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.smartsplit.common.dto.ApiResponse;
import com.smartsplit.expense.client.GroupMemberClient;
import com.smartsplit.expense.client.dto.GroupMemberClientResponse;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc(addFilters = false)
@ActiveProfiles("test")
class ExpenseIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @MockBean
    private GroupMemberClient groupMemberClient;

    @BeforeEach
    void authenticate() {
        SecurityContextHolder.getContext().setAuthentication(
                new UsernamePasswordAuthenticationToken("user-1", null));

        GroupMemberClientResponse user1 = new GroupMemberClientResponse();
        user1.setUserId("user-1");
        GroupMemberClientResponse user2 = new GroupMemberClientResponse();
        user2.setUserId("user-2");
        GroupMemberClientResponse user3 = new GroupMemberClientResponse();
        user3.setUserId("user-3");

        when(groupMemberClient.listMembers(anyString()))
                .thenReturn(ApiResponse.success(List.of(user1, user2, user3)));
    }

    @Test
    void expenseCrudDuplicateAndAttachmentFlow() throws Exception {
        MvcResult createResult = mockMvc.perform(post("/api/v1/expenses")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "groupId": "group-1",
                                  "shopId": "shop-1",
                                  "shopName": "Test Cafe",
                                  "paidByUserId": "user-1",
                                  "title": "Team Lunch",
                                  "amount": 90.00,
                                  "currency": "USD",
                                  "category": "food",
                                  "notes": "Friday lunch",
                                  "tax": 10.00,
                                  "discount": 0.00,
                                  "tip": 0.00,
                                  "serviceCharge": 0.00,
                                  "splitType": "EQUAL",
                                  "expenseDate": "2026-06-30",
                                  "participants": [
                                    { "userId": "user-1" },
                                    { "userId": "user-2" }
                                  ]
                                }
                                """))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.netAmount").value(100.0))
                .andReturn();

        String expenseId = objectMapper.readTree(createResult.getResponse().getContentAsString())
                .path("data").path("id").asText();

        mockMvc.perform(get("/api/v1/expenses/" + expenseId))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.title").value("Team Lunch"));

        mockMvc.perform(get("/api/v1/expenses")
                        .param("groupId", "group-1")
                        .param("category", "food")
                        .param("search", "lunch"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.content[0].id").value(expenseId));

        mockMvc.perform(put("/api/v1/expenses/" + expenseId)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "paidByUserId": "user-1",
                                  "shopName": "Test Cafe",
                                  "title": "Team Lunch Updated",
                                  "amount": 90.00,
                                  "currency": "USD",
                                  "category": "food",
                                  "tax": 10.00,
                                  "discount": 0.00,
                                  "tip": 0.00,
                                  "serviceCharge": 0.00,
                                  "splitType": "EQUAL",
                                  "expenseDate": "2026-06-30",
                                  "participants": [
                                    { "userId": "user-1" },
                                    { "userId": "user-2" },
                                    { "userId": "user-3" }
                                  ]
                                }
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.title").value("Team Lunch Updated"))
                .andExpect(jsonPath("$.data.participants.length()").value(3));

        MvcResult duplicateResult = mockMvc.perform(post("/api/v1/expenses/" + expenseId + "/duplicate"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.title").value("Team Lunch Updated (copy)"))
                .andReturn();

        String duplicateId = objectMapper.readTree(duplicateResult.getResponse().getContentAsString())
                .path("data").path("id").asText();
        assertThat(duplicateId).isNotEqualTo(expenseId);

        mockMvc.perform(post("/api/v1/expenses/" + expenseId + "/attachments")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "fileUrl": "https://cdn.example.com/receipt.jpg",
                                  "fileType": "image/jpeg",
                                  "fileName": "receipt.jpg"
                                }
                                """))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.fileName").value("receipt.jpg"));

        mockMvc.perform(delete("/api/v1/expenses/" + duplicateId))
                .andExpect(status().isOk());

        mockMvc.perform(get("/api/v1/expenses/" + duplicateId))
                .andExpect(status().isNotFound());
    }

    @Test
    void createExpense_shouldIncludeAllGroupMembersWhenParticipantsEmpty() throws Exception {
        mockMvc.perform(post("/api/v1/expenses")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "groupId": "group-1",
                                  "shopId": "shop-1",
                                  "shopName": "Test Cafe",
                                  "paidByUserId": "user-1",
                                  "title": "Group Dinner",
                                  "amount": 60.00,
                                  "currency": "USD",
                                  "splitType": "EQUAL",
                                  "expenseDate": "2026-06-30",
                                  "participants": []
                                }
                                """))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.participants.length()").value(3));
    }

    @Test
    void unauthorizedWithoutAuthentication() throws Exception {
        SecurityContextHolder.clearContext();
        mockMvc.perform(get("/api/v1/expenses"))
                .andExpect(status().isUnauthorized());
    }
}

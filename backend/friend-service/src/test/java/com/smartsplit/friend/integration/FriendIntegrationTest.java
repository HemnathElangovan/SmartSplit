package com.smartsplit.friend.integration;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.smartsplit.common.security.GatewayUserContextFilter;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class FriendIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    void friendRequestAcceptSearchAndRemoveFlow() throws Exception {
        mockMvc.perform(post("/api/v1/friends/request")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "friendUserId": "user-2",
                                  "friendDisplayName": "Friend Two",
                                  "friendEmail": "friend2@example.com",
                                  "message": "Let's connect"
                                }
                                """))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.status").value("PENDING"));

        MvcResult pendingResult = mockMvc.perform(get("/api/v1/friends/requests/pending")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-2"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[0].senderId").value("user-1"))
                .andReturn();

        String requestId = objectMapper.readTree(pendingResult.getResponse().getContentAsString())
                .path("data").get(0).path("id").asText();

        mockMvc.perform(put("/api/v1/friends/request/" + requestId + "/accept")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-2")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "senderDisplayName": "User One",
                                  "senderEmail": "user1@example.com",
                                  "myDisplayName": "Friend Two",
                                  "myEmail": "friend2@example.com"
                                }
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.friendUserId").value("user-1"));

        mockMvc.perform(get("/api/v1/friends")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.content[0].displayName").value("Friend Two"));

        mockMvc.perform(get("/api/v1/friends/search")
                        .param("q", "Friend")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.content[0].friendUserId").value("user-2"));

        mockMvc.perform(get("/api/v1/friends/mutual/user-3")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data").isArray());

        mockMvc.perform(delete("/api/v1/friends/user-2")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1"))
                .andExpect(status().isOk());

        MvcResult listResult = mockMvc.perform(get("/api/v1/friends")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1"))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode friends = objectMapper.readTree(listResult.getResponse().getContentAsString())
                .path("data").path("content");
        assertThat(friends).isEmpty();

        mockMvc.perform(post("/api/v1/friends/request")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-3")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "friendUserId": "user-1",
                                  "friendDisplayName": "User One"
                                }
                                """))
                .andExpect(status().isCreated());

        MvcResult rejectPending = mockMvc.perform(get("/api/v1/friends/requests/pending")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1"))
                .andExpect(status().isOk())
                .andReturn();

        String rejectId = objectMapper.readTree(rejectPending.getResponse().getContentAsString())
                .path("data").get(0).path("id").asText();

        mockMvc.perform(put("/api/v1/friends/request/" + rejectId + "/reject")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("REJECTED"));
    }
}

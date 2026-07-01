package com.smartsplit.group.integration;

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
class GroupIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    void createInviteJoinAndLeaveFlow() throws Exception {
        MvcResult createResult = mockMvc.perform(post("/api/v1/groups")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "owner-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "name": "Integration Group",
                                  "description": "Test group",
                                  "myDisplayName": "Owner User"
                                }
                                """))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.myRole").value("OWNER"))
                .andReturn();

        JsonNode createJson = objectMapper.readTree(createResult.getResponse().getContentAsString());
        String groupId = createJson.path("data").path("id").asText();
        String inviteCode = createJson.path("data").path("inviteCode").asText();

        mockMvc.perform(get("/api/v1/groups/" + groupId)
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "owner-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.name").value("Integration Group"))
                .andExpect(jsonPath("$.data.members").isArray());

        mockMvc.perform(post("/api/v1/groups/" + groupId + "/invite")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "owner-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "userId": "member-1",
                                  "displayName": "Member One",
                                  "message": "Please join"
                                }
                                """))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.status").value("PENDING"));

        MvcResult pendingResult = mockMvc.perform(get("/api/v1/groups/invitations/pending")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "member-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[0].groupName").value("Integration Group"))
                .andReturn();

        String invitationId = objectMapper.readTree(pendingResult.getResponse().getContentAsString())
                .path("data").get(0).path("id").asText();

        mockMvc.perform(put("/api/v1/groups/invitations/" + invitationId + "/accept")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "member-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.role").value("MEMBER"));

        mockMvc.perform(post("/api/v1/groups/" + groupId + "/join")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "member-2")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "inviteCode": "%s",
                                  "displayName": "Member Two"
                                }
                                """.formatted(inviteCode)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.displayName").value("Member Two"));

        mockMvc.perform(get("/api/v1/groups/" + groupId + "/members")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "owner-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.length()").value(3));

        mockMvc.perform(post("/api/v1/groups/" + groupId + "/leave")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "member-2"))
                .andExpect(status().isOk());

        mockMvc.perform(put("/api/v1/groups/" + groupId)
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "owner-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "name": "Updated Group",
                                  "simplifyDebts": false
                                }
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.name").value("Updated Group"))
                .andExpect(jsonPath("$.data.simplifyDebts").value(false));

        mockMvc.perform(get("/api/v1/groups")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "owner-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.content[0].name").value("Updated Group"));

        mockMvc.perform(delete("/api/v1/groups/" + groupId + "/members/member-1")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "owner-1"))
                .andExpect(status().isOk());

        mockMvc.perform(delete("/api/v1/groups/" + groupId)
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "member-1"))
                .andExpect(status().isForbidden());

        mockMvc.perform(delete("/api/v1/groups/" + groupId)
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "owner-1"))
                .andExpect(status().isOk());

        assertThat(groupId).isNotBlank();
        assertThat(inviteCode).isNotBlank();
    }
}

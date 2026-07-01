package com.smartsplit.auth.integration;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class UserSearchIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    void searchUsersExcludesCurrentUserAndMatchesByEmail() throws Exception {
        String suffix = String.valueOf(System.currentTimeMillis());
        String emailA = "search-a-" + suffix + "@example.com";
        String emailB = "search-b-" + suffix + "@example.com";

        String tokenA = registerAndGetToken("User A", emailA);
        registerAndGetToken("User B", emailB);

        mockMvc.perform(get("/api/v1/users/search")
                        .param("q", "search-b-" + suffix)
                        .header("Authorization", "Bearer " + tokenA))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.content[0].email").value(emailB))
                .andExpect(jsonPath("$.data.content[0].displayName").value("User B"));

        mockMvc.perform(get("/api/v1/users/search")
                        .param("q", emailA)
                        .header("Authorization", "Bearer " + tokenA))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.content").isEmpty());

        mockMvc.perform(get("/api/v1/users/search")
                        .param("q", "a")
                        .header("Authorization", "Bearer " + tokenA))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Search query must be at least 2 characters"));
    }

    private String registerAndGetToken(String displayName, String email) throws Exception {
        MvcResult result = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "email": "%s",
                                  "password": "Password123!",
                                  "displayName": "%s"
                                }
                                """.formatted(email, displayName)))
                .andExpect(status().isCreated())
                .andReturn();

        JsonNode json = objectMapper.readTree(result.getResponse().getContentAsString());
        String token = json.path("data").path("accessToken").asText();
        assertThat(token).isNotBlank();
        assertThat(json.path("data").path("user").path("username").asText()).isNotBlank();
        return token;
    }
}

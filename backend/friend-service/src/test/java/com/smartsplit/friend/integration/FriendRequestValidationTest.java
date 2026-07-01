package com.smartsplit.friend.integration;

import com.smartsplit.common.security.GatewayUserContextFilter;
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

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class FriendRequestValidationTest {

    @Autowired
    private MockMvc mockMvc;

    @Test
    void cannotSendFriendRequestToSelf() throws Exception {
        mockMvc.perform(post("/api/v1/friends/request")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "friendUserId": "user-1",
                                  "friendDisplayName": "User One"
                                }
                                """))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("You cannot send a friend request to yourself."));
    }

    @Test
    void cannotSendDuplicatePendingRequest() throws Exception {
        String body = """
                {
                  "friendUserId": "user-2",
                  "friendDisplayName": "Friend Two"
                }
                """;

        mockMvc.perform(post("/api/v1/friends/request")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-10")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isCreated());

        mockMvc.perform(post("/api/v1/friends/request")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-10")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message")
                        .value("You already have a pending friend request to this user."));
    }

    @Test
    void cannotSendWhenIncomingRequestAlreadyExists() throws Exception {
        mockMvc.perform(post("/api/v1/friends/request")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-20")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "friendUserId": "user-21",
                                  "friendDisplayName": "User 21"
                                }
                                """))
                .andExpect(status().isCreated());

        mockMvc.perform(post("/api/v1/friends/request")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "user-21")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "friendUserId": "user-20",
                                  "friendDisplayName": "User 20"
                                }
                                """))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value(
                        "This user has already sent you a friend request. Check your pending requests."));
    }
}

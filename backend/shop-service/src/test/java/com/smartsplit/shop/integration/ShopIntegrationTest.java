package com.smartsplit.shop.integration;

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
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class ShopIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    void shopMenuAndFrequentOrderFlow() throws Exception {
        MvcResult createResult = mockMvc.perform(post("/api/v1/shops")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "owner-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "name": "Integration Cafe",
                                  "address": "456 Test Lane",
                                  "latitude": 12.97,
                                  "longitude": 77.59,
                                  "merchantUpi": "cafe@upi",
                                  "qrData": "upi://pay?pa=cafe@upi"
                                }
                                """))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.name").value("Integration Cafe"))
                .andReturn();

        String shopId = objectMapper.readTree(createResult.getResponse().getContentAsString())
                .path("data").path("id").asText();

        MvcResult categoryResult = mockMvc.perform(post("/api/v1/shops/" + shopId + "/menu/categories")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "owner-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "name": "Beverages",
                                  "description": "Hot and cold drinks",
                                  "sortOrder": 1
                                }
                                """))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.name").value("Beverages"))
                .andReturn();

        String categoryId = objectMapper.readTree(categoryResult.getResponse().getContentAsString())
                .path("data").path("id").asText();

        MvcResult itemResult = mockMvc.perform(post("/api/v1/shops/" + shopId + "/menu/items")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "owner-1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "categoryId": "%s",
                                  "name": "Espresso",
                                  "description": "Single shot",
                                  "price": 3.50,
                                  "available": true
                                }
                                """.formatted(categoryId)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.name").value("Espresso"))
                .andReturn();

        String itemId = objectMapper.readTree(itemResult.getResponse().getContentAsString())
                .path("data").path("id").asText();

        mockMvc.perform(get("/api/v1/shops/" + shopId)
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "owner-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.categories[0].items[0].name").value("Espresso"));

        mockMvc.perform(post("/api/v1/shops/" + shopId + "/orders/frequent/" + itemId)
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "owner-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.orderCount").value(1));

        mockMvc.perform(post("/api/v1/shops/" + shopId + "/orders/frequent/" + itemId)
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "owner-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.orderCount").value(2));

        MvcResult frequentResult = mockMvc.perform(get("/api/v1/shops/" + shopId + "/orders/frequent")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "owner-1"))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode frequentItems = objectMapper.readTree(frequentResult.getResponse().getContentAsString())
                .path("data");
        assertThat(frequentItems.isArray()).isTrue();
        assertThat(frequentItems.get(0).path("menuItemId").asText()).isEqualTo(itemId);
        assertThat(frequentItems.get(0).path("orderCount").asInt()).isEqualTo(2);

        mockMvc.perform(get("/api/v1/shops/search")
                        .param("q", "Integration")
                        .header(GatewayUserContextFilter.USER_ID_HEADER, "owner-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.content[0].name").value("Integration Cafe"));
    }
}

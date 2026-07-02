package com.smartsplit.settlement.config;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Contact;
import io.swagger.v3.oas.models.info.Info;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * OpenAPI configuration for settlement-service Swagger documentation.
 */
@Configuration
public class OpenApiConfig {

    /**
     * Configures the OpenAPI document metadata.
     *
     * @return OpenAPI bean
     */
    @Bean
    public OpenAPI settlementOpenApi() {
        return new OpenAPI()
                .info(new Info()
                        .title("SmartSplit Settlement Service API")
                        .description("Group settlement optimization and lifecycle management")
                        .version("1.0.0")
                        .contact(new Contact().name("SmartSplit").email("support@smartsplit.com")));
    }
}

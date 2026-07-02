package com.smartsplit.settlement.client;

import com.smartsplit.common.security.GatewayUserContextFilter;
import com.smartsplit.common.security.SecurityUtils;
import feign.RequestInterceptor;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * Feign configuration that forwards the authenticated user context to expense-service.
 */
@Configuration
public class ExpenseBalanceClientConfig {

    /**
     * Propagates the gateway user id header on outbound Feign requests.
     *
     * @return request interceptor bean
     */
    @Bean
    public RequestInterceptor userIdRequestInterceptor() {
        return template -> template.header(
                GatewayUserContextFilter.USER_ID_HEADER, SecurityUtils.getCurrentUserId());
    }
}

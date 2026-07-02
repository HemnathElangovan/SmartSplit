package com.smartsplit.expense.client;

import com.smartsplit.common.security.GatewayUserContextFilter;
import com.smartsplit.common.security.SecurityUtils;
import feign.RequestInterceptor;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class GroupMemberClientConfig {

    @Bean
    public RequestInterceptor userIdRequestInterceptor() {
        return template -> template.header(
                GatewayUserContextFilter.USER_ID_HEADER, SecurityUtils.getCurrentUserId());
    }
}

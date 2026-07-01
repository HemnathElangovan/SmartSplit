package com.smartsplit.common.config;

import com.smartsplit.common.security.GatewayUserContextFilter;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

@Configuration
@EnableWebSecurity
@ConditionalOnProperty(name = "smartsplit.security.mode", havingValue = "gateway-user")
public class MicroserviceSecurityConfig {

  @Bean
  public GatewayUserContextFilter gatewayUserContextFilter() {
    return new GatewayUserContextFilter();
  }

  @Bean
  public SecurityFilterChain securityFilterChain(
      HttpSecurity http, GatewayUserContextFilter gatewayUserContextFilter) throws Exception {
    http.csrf(AbstractHttpConfigurer::disable)
        .sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
        .authorizeHttpRequests(
            auth ->
                auth.requestMatchers("/actuator/**", "/v3/api-docs/**", "/swagger-ui/**")
                    .permitAll()
                    .anyRequest()
                    .authenticated())
        .addFilterBefore(gatewayUserContextFilter, UsernamePasswordAuthenticationFilter.class);
    return http.build();
  }
}

package com.smartsplit.auth.config;

import lombok.Getter;
import lombok.Setter;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.context.annotation.Configuration;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@Configuration
@ConfigurationProperties(prefix = "smartsplit.password-reset")
@Getter
@Setter
public class PasswordResetProperties {

    private String frontendBaseUrl = "http://localhost:61798";
    private int expiryHours = 1;

    public String buildResetLink(String rawToken) {
        String baseUrl = frontendBaseUrl.endsWith("/")
                ? frontendBaseUrl.substring(0, frontendBaseUrl.length() - 1)
                : frontendBaseUrl;
        String encodedToken = URLEncoder.encode(rawToken, StandardCharsets.UTF_8);
        return baseUrl + "/#/reset-password?token=" + encodedToken;
    }
}

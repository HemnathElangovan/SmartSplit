package com.smartsplit.auth.config;

import lombok.Getter;
import lombok.Setter;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.context.annotation.Configuration;

@Configuration
@ConfigurationProperties(prefix = "smartsplit.mail")
@Getter
@Setter
public class MailProperties {

    private boolean enabled = false;
    private String from = "noreply@smartsplit.local";
}

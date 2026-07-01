package com.smartsplit.group;

import com.smartsplit.common.config.MicroserviceSecurityConfig;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Import;

@SpringBootApplication(scanBasePackages = {"com.smartsplit.group", "com.smartsplit.common"})
@Import(MicroserviceSecurityConfig.class)
public class GroupServiceApplication {

    public static void main(String[] args) {
        SpringApplication.run(GroupServiceApplication.class, args);
    }
}

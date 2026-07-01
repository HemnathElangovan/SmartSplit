package com.smartsplit.friend;

import com.smartsplit.common.config.MicroserviceSecurityConfig;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Import;

@SpringBootApplication(scanBasePackages = {"com.smartsplit.friend", "com.smartsplit.common"})
@Import(MicroserviceSecurityConfig.class)
public class FriendServiceApplication {

    public static void main(String[] args) {
        SpringApplication.run(FriendServiceApplication.class, args);
    }
}

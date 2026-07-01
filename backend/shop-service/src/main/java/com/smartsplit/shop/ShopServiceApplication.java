package com.smartsplit.shop;

import com.smartsplit.common.config.MicroserviceSecurityConfig;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Import;

@SpringBootApplication(scanBasePackages = {"com.smartsplit.shop", "com.smartsplit.common"})
@Import(MicroserviceSecurityConfig.class)
public class ShopServiceApplication {

    public static void main(String[] args) {
        SpringApplication.run(ShopServiceApplication.class, args);
    }
}

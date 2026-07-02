package com.smartsplit.settlement;

import com.smartsplit.common.config.MicroserviceSecurityConfig;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.openfeign.EnableFeignClients;
import org.springframework.context.annotation.Import;

/**
 * Entry point for the SmartSplit settlement microservice.
 */
@SpringBootApplication(scanBasePackages = {"com.smartsplit.settlement", "com.smartsplit.common"})
@Import(MicroserviceSecurityConfig.class)
@EnableFeignClients(basePackages = "com.smartsplit.settlement.client")
public class SettlementServiceApplication {

    public static void main(String[] args) {
        SpringApplication.run(SettlementServiceApplication.class, args);
    }
}

package com.smartsplit.payment;

import com.smartsplit.common.config.MicroserviceSecurityConfig;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Import;

/**
 * Entry point for the SmartSplit payment microservice.
 */
@SpringBootApplication(scanBasePackages = {"com.smartsplit.payment", "com.smartsplit.common"})
@Import(MicroserviceSecurityConfig.class)
public class PaymentServiceApplication {

    public static void main(String[] args) {
        SpringApplication.run(PaymentServiceApplication.class, args);
    }
}

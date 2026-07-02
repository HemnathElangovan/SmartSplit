package com.smartsplit.expense;

import com.smartsplit.common.config.MicroserviceSecurityConfig;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.openfeign.EnableFeignClients;
import org.springframework.context.annotation.Import;

@SpringBootApplication(scanBasePackages = {"com.smartsplit.expense", "com.smartsplit.common"})
@EnableFeignClients(basePackages = "com.smartsplit.expense.client")
@Import(MicroserviceSecurityConfig.class)
public class ExpenseServiceApplication {

    public static void main(String[] args) {
        SpringApplication.run(ExpenseServiceApplication.class, args);
    }
}

package com.smartsplit.settlement;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@SpringBootApplication
public class SettlementServiceApplication {

    public static void main(String[] args) {
        SpringApplication.run(SettlementServiceApplication.class, args);
    }

    @RestController
    static class ServiceInfoController {
        @GetMapping("/api/v1/settlements/health")
        Map<String, String> health() {
            return Map.of("service", "settlement-service", "status", "UP", "phase", "stub");
        }
    }
}

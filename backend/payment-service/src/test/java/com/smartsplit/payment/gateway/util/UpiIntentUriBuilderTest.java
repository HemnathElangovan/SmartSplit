package com.smartsplit.payment.gateway.util;

import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * Unit tests for UPI intent URI generation.
 */
class UpiIntentUriBuilderTest {

    @Test
    void buildsValidUpiIntentUri() {
        String uri = UpiIntentUriBuilder.build(
                "merchant@upi",
                "SmartSplit User",
                new BigDecimal("150.50"),
                "INR",
                "Group settlement",
                "UPI-REF-12345");

        assertThat(uri).startsWith("upi://pay?");
        assertThat(uri).contains("pa=merchant%40upi");
        assertThat(uri).contains("am=150.50");
        assertThat(uri).contains("cu=INR");
        assertThat(uri).contains("tr=UPI-REF-12345");
    }
}

package com.smartsplit.payment.util;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.time.ZoneOffset;
import java.time.format.DateTimeFormatter;

/**
 * Shared helpers for payment monetary and receipt operations.
 */
public final class PaymentUtils {

    private static final int SCALE = 2;
    private static final RoundingMode ROUNDING = RoundingMode.HALF_UP;
    private static final DateTimeFormatter RECEIPT_FORMAT =
            DateTimeFormatter.ofPattern("yyyyMMddHHmmss").withZone(ZoneOffset.UTC);

    private PaymentUtils() {
    }

    /**
     * Normalizes a monetary value to the platform scale.
     *
     * @param value raw amount
     * @return scaled amount
     */
    public static BigDecimal scale(BigDecimal value) {
        if (value == null) {
            return BigDecimal.ZERO.setScale(SCALE, ROUNDING);
        }
        return value.setScale(SCALE, ROUNDING);
    }

    /**
     * Generates a unique human-readable receipt number.
     *
     * @return receipt number
     */
    public static String generateReceiptNumber() {
        return "RCP-" + RECEIPT_FORMAT.format(Instant.now()) + "-" + (int) (Math.random() * 9000 + 1000);
    }

    /**
     * Returns true when the payment has passed its expiry timestamp.
     *
     * @param expiresAt expiry timestamp
     * @return whether expired
     */
    public static boolean isExpired(Instant expiresAt) {
        return expiresAt != null && Instant.now().isAfter(expiresAt);
    }
}

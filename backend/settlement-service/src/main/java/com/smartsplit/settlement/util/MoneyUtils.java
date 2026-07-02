package com.smartsplit.settlement.util;

import java.math.BigDecimal;
import java.math.RoundingMode;

/**
 * Shared monetary helpers for settlement calculations.
 */
public final class MoneyUtils {

    private static final int SCALE = 2;
    private static final RoundingMode ROUNDING = RoundingMode.HALF_UP;

    private MoneyUtils() {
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
     * Returns true when the amount is effectively zero after scaling.
     *
     * @param value amount to evaluate
     * @return whether the amount is zero
     */
    public static boolean isZero(BigDecimal value) {
        return scale(value).compareTo(BigDecimal.ZERO) == 0;
    }
}

package com.smartsplit.payment.gateway.util;

import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

/**
 * Builds NPCI-compliant UPI intent URIs for mobile deep-link payments.
 */
public final class UpiIntentUriBuilder {

    private UpiIntentUriBuilder() {
    }

    /**
     * Builds a UPI pay intent URI.
     *
     * @param receiverVpa receiver virtual payment address
     * @param payeeName   display name of payee
     * @param amount      payment amount
     * @param currency    ISO currency code (INR for UPI)
     * @param note        transaction note
     * @param transactionReference unique transaction reference (tr)
     * @return encoded UPI intent URI
     */
    public static String build(
            String receiverVpa,
            String payeeName,
            BigDecimal amount,
            String currency,
            String note,
            String transactionReference) {
        StringBuilder uri = new StringBuilder("upi://pay");
        append(uri, "pa", receiverVpa);
        append(uri, "pn", payeeName != null ? payeeName : "SmartSplit");
        append(uri, "am", amount.toPlainString());
        append(uri, "cu", currency != null ? currency : "INR");
        if (note != null && !note.isBlank()) {
            append(uri, "tn", note);
        }
        append(uri, "tr", transactionReference);
        return uri.toString();
    }

    private static void append(StringBuilder uri, String key, String value) {
        uri.append(uri.indexOf("?") >= 0 ? "&" : "?");
        uri.append(key).append("=").append(encode(value));
    }

    private static String encode(String value) {
        return URLEncoder.encode(value, StandardCharsets.UTF_8);
    }
}

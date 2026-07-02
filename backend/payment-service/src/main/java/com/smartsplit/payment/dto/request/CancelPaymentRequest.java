package com.smartsplit.payment.dto.request;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Request payload for cancelling a payment.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CancelPaymentRequest {

    private String note;
}

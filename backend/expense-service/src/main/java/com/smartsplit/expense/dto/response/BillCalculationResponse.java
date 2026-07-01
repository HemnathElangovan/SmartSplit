package com.smartsplit.expense.dto.response;

import com.smartsplit.expense.entity.SplitType;
import lombok.Builder;
import lombok.Data;

import java.math.BigDecimal;
import java.util.List;

@Data
@Builder
public class BillCalculationResponse {

    private BigDecimal subtotal;
    private BigDecimal tax;
    private BigDecimal discount;
    private BigDecimal serviceCharge;
    private BigDecimal tip;
    private BigDecimal grandTotal;
    private String currency;
    private SplitType splitType;
    private List<ParticipantShareResponse> participantShares;
}

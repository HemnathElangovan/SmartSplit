package com.smartsplit.expense.dto.response;

import com.smartsplit.expense.entity.SplitType;
import lombok.Builder;
import lombok.Data;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;

@Data
@Builder
public class ExpenseResponse {

    private String id;
    private String groupId;
    private String shopId;
    private String shopName;
    private String paidByUserId;
    private String createdByUserId;
    private String title;
    private BigDecimal amount;
    private BigDecimal subtotal;
    private BigDecimal netAmount;
    private BigDecimal grandTotal;
    private String currency;
    private String category;
    private String notes;
    private BigDecimal tax;
    private BigDecimal discount;
    private BigDecimal tip;
    private BigDecimal serviceCharge;
    private SplitType splitType;
    private LocalDate expenseDate;
    private List<ExpenseItemResponse> items;
    private List<ExpenseParticipantResponse> participants;
    private List<ExpenseAttachmentResponse> attachments;
    private Instant createdAt;
    private Instant updatedAt;
}

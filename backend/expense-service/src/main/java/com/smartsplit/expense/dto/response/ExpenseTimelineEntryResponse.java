package com.smartsplit.expense.dto.response;

import com.smartsplit.expense.entity.SplitType;
import lombok.Builder;
import lombok.Data;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;

@Data
@Builder
public class ExpenseTimelineEntryResponse {

    private String id;
    private String groupId;
    private String shopId;
    private String shopName;
    private String title;
    private BigDecimal grandTotal;
    private String currency;
    private String paidByUserId;
    private SplitType splitType;
    private LocalDate expenseDate;
    private int participantCount;
    private boolean hasReceipt;
    private Instant createdAt;
}

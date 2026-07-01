package com.smartsplit.expense.dto.response;

import lombok.Builder;
import lombok.Data;

import java.time.Instant;

@Data
@Builder
public class ExpenseAttachmentResponse {

    private String id;
    private String fileUrl;
    private String fileType;
    private String fileName;
    private Instant createdAt;
}

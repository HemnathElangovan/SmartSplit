package com.smartsplit.expense.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class AddAttachmentRequest {

    @NotBlank
    @Size(max = 500)
    private String fileUrl;

    @Size(max = 100)
    private String fileType;

    @NotBlank
    @Size(max = 255)
    private String fileName;
}

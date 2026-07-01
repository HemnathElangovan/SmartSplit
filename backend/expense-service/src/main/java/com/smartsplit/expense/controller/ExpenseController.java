package com.smartsplit.expense.controller;

import com.smartsplit.common.dto.ApiResponse;
import com.smartsplit.common.dto.PageResponse;
import com.smartsplit.expense.dto.request.AddAttachmentRequest;
import com.smartsplit.expense.dto.request.CalculateBillRequest;
import com.smartsplit.expense.dto.request.CreateExpenseRequest;
import com.smartsplit.expense.dto.request.UpdateExpenseRequest;
import com.smartsplit.expense.dto.response.BillCalculationResponse;
import com.smartsplit.expense.dto.response.ExpenseAttachmentResponse;
import com.smartsplit.expense.dto.response.ExpenseResponse;
import com.smartsplit.expense.dto.response.ExpenseTimelineEntryResponse;
import com.smartsplit.expense.service.ExpenseService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;

@RestController
@RequestMapping("/api/v1/expenses")
@RequiredArgsConstructor
@Tag(name = "Expenses", description = "Expense management APIs")
public class ExpenseController {

    private final ExpenseService expenseService;

    @PostMapping("/calculate")
    @Operation(summary = "Preview bill calculation without saving")
    public ResponseEntity<ApiResponse<BillCalculationResponse>> calculate(
            @Valid @RequestBody CalculateBillRequest request) {
        return ResponseEntity.ok(ApiResponse.success(expenseService.calculateBill(request)));
    }

    @PostMapping
    @Operation(summary = "Create an expense")
    public ResponseEntity<ApiResponse<ExpenseResponse>> create(@Valid @RequestBody CreateExpenseRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Expense created", expenseService.create(request)));
    }

    @GetMapping
    @Operation(summary = "List expenses with filters, search, pagination, and sorting")
    public ResponseEntity<ApiResponse<PageResponse<ExpenseResponse>>> list(
            @RequestParam(required = false) String groupId,
            @RequestParam(required = false) String shopId,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate from,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate to,
            @RequestParam(required = false) String search,
            @PageableDefault(size = 20, sort = "expenseDate", direction = Sort.Direction.DESC) Pageable pageable) {
        return ResponseEntity.ok(ApiResponse.success(
                expenseService.list(groupId, shopId, category, from, to, search, pageable)));
    }

    @GetMapping("/recent")
    @Operation(summary = "Get recent expenses timeline")
    public ResponseEntity<ApiResponse<PageResponse<ExpenseTimelineEntryResponse>>> recent(
            @PageableDefault(size = 20, sort = "expenseDate", direction = Sort.Direction.DESC) Pageable pageable) {
        return ResponseEntity.ok(ApiResponse.success(expenseService.getRecent(pageable)));
    }

    @GetMapping("/timeline")
    @Operation(summary = "Get expense timeline with filters and search")
    public ResponseEntity<ApiResponse<PageResponse<ExpenseTimelineEntryResponse>>> timeline(
            @RequestParam(required = false) String groupId,
            @RequestParam(required = false) String shopId,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate from,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate to,
            @RequestParam(required = false) String search,
            @PageableDefault(size = 20, sort = "expenseDate", direction = Sort.Direction.DESC) Pageable pageable) {
        return ResponseEntity.ok(ApiResponse.success(
                expenseService.getTimeline(groupId, shopId, category, from, to, search, pageable)));
    }

    @GetMapping("/{id}")
    @Operation(summary = "Get expense by id")
    public ResponseEntity<ApiResponse<ExpenseResponse>> getById(@PathVariable String id) {
        return ResponseEntity.ok(ApiResponse.success(expenseService.getById(id)));
    }

    @PutMapping("/{id}")
    @Operation(summary = "Update an expense")
    public ResponseEntity<ApiResponse<ExpenseResponse>> update(
            @PathVariable String id,
            @Valid @RequestBody UpdateExpenseRequest request) {
        return ResponseEntity.ok(ApiResponse.success("Expense updated", expenseService.update(id, request)));
    }

    @DeleteMapping("/{id}")
    @Operation(summary = "Delete an expense")
    public ResponseEntity<ApiResponse<Void>> delete(@PathVariable String id) {
        expenseService.delete(id);
        return ResponseEntity.ok(ApiResponse.success("Expense deleted", null));
    }

    @PostMapping("/{id}/duplicate")
    @Operation(summary = "Duplicate an expense")
    public ResponseEntity<ApiResponse<ExpenseResponse>> duplicate(@PathVariable String id) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Expense duplicated", expenseService.duplicate(id)));
    }

    @PostMapping("/{id}/attachments")
    @Operation(summary = "Add attachment metadata to an expense")
    public ResponseEntity<ApiResponse<ExpenseAttachmentResponse>> addAttachment(
            @PathVariable String id,
            @Valid @RequestBody AddAttachmentRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Attachment added", expenseService.addAttachment(id, request)));
    }
}

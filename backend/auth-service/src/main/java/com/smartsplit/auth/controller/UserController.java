package com.smartsplit.auth.controller;

import com.smartsplit.auth.dto.response.UserSearchResponse;
import com.smartsplit.auth.service.UserService;
import com.smartsplit.common.dto.ApiResponse;
import com.smartsplit.common.dto.PageResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/users")
@RequiredArgsConstructor
@Tag(name = "Users", description = "User search endpoints")
public class UserController {

    private final UserService userService;

    @GetMapping("/search")
    @Operation(summary = "Search users by email, username, display name, or phone")
    public ResponseEntity<ApiResponse<PageResponse<UserSearchResponse>>> searchUsers(
            @RequestParam String q,
            @PageableDefault(size = 20, sort = "displayName", direction = Sort.Direction.ASC) Pageable pageable) {
        return ResponseEntity.ok(ApiResponse.success(userService.searchUsers(q, pageable)));
    }
}

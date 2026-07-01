package com.smartsplit.auth.service;

import com.smartsplit.auth.dto.response.UserSearchResponse;
import com.smartsplit.auth.entity.User;
import com.smartsplit.auth.entity.UserStatus;
import com.smartsplit.auth.mapper.UserMapper;
import com.smartsplit.auth.repository.UserRepository;
import com.smartsplit.auth.security.CustomUserDetailsService;
import com.smartsplit.common.dto.PageResponse;
import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.common.exception.ErrorCode;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class UserService {

    private final UserRepository userRepository;
    private final UserMapper userMapper;
    private final CustomUserDetailsService userDetailsService;

    @Transactional(readOnly = true)
    public PageResponse<UserSearchResponse> searchUsers(String query, Pageable pageable) {
        if (query == null || query.trim().length() < 2) {
            throw new BusinessException(
                    ErrorCode.VALIDATION_ERROR, "Search query must be at least 2 characters");
        }

        User currentUser = getCurrentUser();
        String trimmed = query.trim();
        Page<UserSearchResponse> page = userRepository
                .searchActiveUsers(trimmed, currentUser.getId(), pageable)
                .map(userMapper::toSearchResponse);
        return PageResponse.from(page);
    }

    private User getCurrentUser() {
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        User user = userDetailsService.loadEntityByEmail(email);
        if (user.getStatus() != UserStatus.ACTIVE) {
            throw new BusinessException(ErrorCode.AUTH_USER_SUSPENDED);
        }
        return user;
    }
}

package com.smartsplit.common.exception;

import lombok.Getter;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;

@Getter
@RequiredArgsConstructor
public enum ErrorCode {

    AUTH_INVALID_CREDENTIALS("Invalid email or password", HttpStatus.UNAUTHORIZED),
    AUTH_EMAIL_ALREADY_EXISTS("Email is already registered", HttpStatus.CONFLICT),
    AUTH_PHONE_ALREADY_EXISTS("Phone number is already registered", HttpStatus.CONFLICT),
    AUTH_TOKEN_EXPIRED("Access token has expired", HttpStatus.UNAUTHORIZED),
    AUTH_TOKEN_INVALID("Invalid or malformed token", HttpStatus.UNAUTHORIZED),
    AUTH_REFRESH_TOKEN_INVALID("Invalid or expired refresh token", HttpStatus.UNAUTHORIZED),
    AUTH_REFRESH_TOKEN_REVOKED("Refresh token has been revoked", HttpStatus.UNAUTHORIZED),
    AUTH_USER_NOT_FOUND("User not found", HttpStatus.NOT_FOUND),
    AUTH_USER_SUSPENDED("User account is suspended", HttpStatus.FORBIDDEN),
    AUTH_PASSWORD_MISMATCH("Current password is incorrect", HttpStatus.BAD_REQUEST),
    AUTH_RESET_TOKEN_INVALID("Invalid or expired password reset token", HttpStatus.BAD_REQUEST),
    AUTH_RESET_TOKEN_USED("Password reset token has already been used", HttpStatus.BAD_REQUEST),
    UNAUTHORIZED("Authentication required", HttpStatus.UNAUTHORIZED),
    FORBIDDEN("Access denied", HttpStatus.FORBIDDEN),
    NOT_FOUND("Resource not found", HttpStatus.NOT_FOUND),
    CONFLICT("Resource conflict", HttpStatus.CONFLICT),
    FRIEND_REQUEST_EXISTS("Friend request already exists", HttpStatus.CONFLICT),
    FRIEND_REQUEST_ALREADY_RECEIVED("Friend request already received", HttpStatus.CONFLICT),
    FRIEND_REQUEST_NOT_FOUND("Friend request not found", HttpStatus.NOT_FOUND),
    FRIEND_ALREADY_EXISTS("Users are already friends", HttpStatus.CONFLICT),
    FRIEND_NOT_FOUND("Friend not found", HttpStatus.NOT_FOUND),
    CANNOT_FRIEND_SELF("Cannot send friend request to yourself", HttpStatus.BAD_REQUEST),
    GROUP_NOT_FOUND("Group not found", HttpStatus.NOT_FOUND),
    GROUP_MEMBER_NOT_FOUND("Group member not found", HttpStatus.NOT_FOUND),
    GROUP_INVITE_NOT_FOUND("Group invitation not found", HttpStatus.NOT_FOUND),
    GROUP_FORBIDDEN("Insufficient group permissions", HttpStatus.FORBIDDEN),
    SHOP_NOT_FOUND("Shop not found", HttpStatus.NOT_FOUND),
    MENU_ITEM_NOT_FOUND("Menu item not found", HttpStatus.NOT_FOUND),
    EXPENSE_NOT_FOUND("Expense not found", HttpStatus.NOT_FOUND),
    EXPENSE_FORBIDDEN("Insufficient expense permissions", HttpStatus.FORBIDDEN),
    VALIDATION_ERROR("Validation failed", HttpStatus.BAD_REQUEST),
    INTERNAL_ERROR("An unexpected error occurred", HttpStatus.INTERNAL_SERVER_ERROR);

    private final String message;
    private final HttpStatus httpStatus;
}

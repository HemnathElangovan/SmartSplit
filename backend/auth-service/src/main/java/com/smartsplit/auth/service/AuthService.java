package com.smartsplit.auth.service;

import com.smartsplit.auth.config.JwtProperties;
import com.smartsplit.auth.config.PasswordResetProperties;
import com.smartsplit.auth.dto.request.ChangePasswordRequest;
import com.smartsplit.auth.dto.request.ForgotPasswordRequest;
import com.smartsplit.auth.dto.request.LoginRequest;
import com.smartsplit.auth.dto.request.LogoutRequest;
import com.smartsplit.auth.dto.request.RefreshTokenRequest;
import com.smartsplit.auth.dto.request.RegisterRequest;
import com.smartsplit.auth.dto.request.ResetPasswordRequest;
import com.smartsplit.auth.dto.response.AuthTokenResponse;
import com.smartsplit.auth.dto.response.MessageResponse;
import com.smartsplit.auth.dto.response.UserResponse;
import com.smartsplit.auth.entity.PasswordResetToken;
import com.smartsplit.auth.entity.RefreshToken;
import com.smartsplit.auth.entity.User;
import com.smartsplit.auth.entity.UserStatus;
import com.smartsplit.auth.mapper.UserMapper;
import com.smartsplit.auth.repository.PasswordResetTokenRepository;
import com.smartsplit.auth.repository.RefreshTokenRepository;
import com.smartsplit.auth.repository.UserRepository;
import com.smartsplit.auth.security.CustomUserDetailsService;
import com.smartsplit.auth.security.JwtTokenProvider;
import com.smartsplit.auth.security.TokenHasher;
import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.common.exception.ErrorCode;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.temporal.ChronoUnit;

@Slf4j
@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserRepository userRepository;
    private final RefreshTokenRepository refreshTokenRepository;
    private final PasswordResetTokenRepository passwordResetTokenRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtTokenProvider jwtTokenProvider;
    private final TokenHasher tokenHasher;
    private final UserMapper userMapper;
    private final CustomUserDetailsService userDetailsService;
    private final JwtProperties jwtProperties;
    private final UsernameGenerator usernameGenerator;
    private final PasswordResetProperties passwordResetProperties;
    private final EmailService emailService;

    @Transactional
    public AuthTokenResponse register(RegisterRequest request) {
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new BusinessException(ErrorCode.AUTH_EMAIL_ALREADY_EXISTS);
        }
        if (request.getPhone() != null && !request.getPhone().isBlank()
                && userRepository.existsByPhone(request.getPhone())) {
            throw new BusinessException(ErrorCode.AUTH_PHONE_ALREADY_EXISTS);
        }

        String email = request.getEmail().toLowerCase().trim();
        String displayName = request.getDisplayName().trim();

        User user = User.builder()
                .email(email)
                .username(usernameGenerator.generateUnique(email, displayName))
                .phone(request.getPhone() != null && !request.getPhone().isBlank() ? request.getPhone().trim() : null)
                .passwordHash(passwordEncoder.encode(request.getPassword()))
                .displayName(displayName)
                .emailVerified(false)
                .status(UserStatus.ACTIVE)
                .build();

        user = userRepository.save(user);
        return buildAuthResponse(user, null);
    }

    @Transactional
    public AuthTokenResponse login(LoginRequest request) {
        User user = userRepository.findByEmail(request.getEmail().toLowerCase().trim())
                .orElseThrow(() -> new BusinessException(ErrorCode.AUTH_INVALID_CREDENTIALS));

        if (user.getStatus() == UserStatus.SUSPENDED) {
            throw new BusinessException(ErrorCode.AUTH_USER_SUSPENDED);
        }
        if (user.getStatus() == UserStatus.DELETED) {
            throw new BusinessException(ErrorCode.AUTH_USER_NOT_FOUND);
        }
        if (!passwordEncoder.matches(request.getPassword(), user.getPasswordHash())) {
            throw new BusinessException(ErrorCode.AUTH_INVALID_CREDENTIALS);
        }

        user.setLastLoginAt(Instant.now());
        userRepository.save(user);

        return buildAuthResponse(user, request.getDeviceInfo());
    }

    @Transactional
    public AuthTokenResponse refresh(RefreshTokenRequest request) {
        String tokenHash = tokenHasher.hash(request.getRefreshToken());
        RefreshToken refreshToken = refreshTokenRepository.findByTokenHash(tokenHash)
                .orElseThrow(() -> new BusinessException(ErrorCode.AUTH_REFRESH_TOKEN_INVALID));

        if (refreshToken.isRevoked()) {
            throw new BusinessException(ErrorCode.AUTH_REFRESH_TOKEN_REVOKED);
        }
        if (refreshToken.isExpired()) {
            throw new BusinessException(ErrorCode.AUTH_REFRESH_TOKEN_INVALID);
        }

        User user = refreshToken.getUser();
        if (user.getStatus() != UserStatus.ACTIVE) {
            throw new BusinessException(ErrorCode.AUTH_USER_SUSPENDED);
        }

        refreshToken.setRevokedAt(Instant.now());
        refreshTokenRepository.save(refreshToken);

        return buildAuthResponse(user, refreshToken.getDeviceInfo());
    }

    @Transactional
    public MessageResponse forgotPassword(ForgotPasswordRequest request) {
        userRepository.findByEmail(request.getEmail().toLowerCase().trim())
                .ifPresent(user -> {
                    String rawToken = tokenHasher.generateRawToken();
                    String tokenHash = tokenHasher.hash(rawToken);

                    PasswordResetToken resetToken = PasswordResetToken.builder()
                            .user(user)
                            .tokenHash(tokenHash)
                            .expiresAt(Instant.now().plus(
                                    passwordResetProperties.getExpiryHours(), ChronoUnit.HOURS))
                            .build();
                    passwordResetTokenRepository.save(resetToken);

                    emailService.sendResetEmail(user.getEmail(), user.getDisplayName(), rawToken);
                });

        return MessageResponse.builder()
                .message("If the email exists, a password reset link has been sent")
                .build();
    }

    @Transactional
    public MessageResponse resetPassword(ResetPasswordRequest request) {
        String tokenHash = tokenHasher.hash(request.getToken());
        PasswordResetToken resetToken = passwordResetTokenRepository.findByTokenHash(tokenHash)
                .orElseThrow(() -> new BusinessException(ErrorCode.AUTH_RESET_TOKEN_INVALID));

        if (resetToken.isUsed()) {
            throw new BusinessException(ErrorCode.AUTH_RESET_TOKEN_USED);
        }
        if (resetToken.isExpired()) {
            throw new BusinessException(ErrorCode.AUTH_RESET_TOKEN_INVALID);
        }

        User user = resetToken.getUser();
        user.setPasswordHash(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);

        resetToken.setUsedAt(Instant.now());
        passwordResetTokenRepository.save(resetToken);

        return MessageResponse.builder()
                .message("Password has been reset successfully")
                .build();
    }

    @Transactional
    public MessageResponse changePassword(ChangePasswordRequest request) {
        User user = getCurrentUser();

        if (!passwordEncoder.matches(request.getCurrentPassword(), user.getPasswordHash())) {
            throw new BusinessException(ErrorCode.AUTH_PASSWORD_MISMATCH);
        }

        user.setPasswordHash(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);

        return MessageResponse.builder()
                .message("Password changed successfully")
                .build();
    }

    @Transactional
    public MessageResponse logout(LogoutRequest request) {
        String tokenHash = tokenHasher.hash(request.getRefreshToken());
        refreshTokenRepository.findByTokenHash(tokenHash).ifPresent(token -> {
            token.setRevokedAt(Instant.now());
            refreshTokenRepository.save(token);
        });

        return MessageResponse.builder()
                .message("Logged out successfully")
                .build();
    }

    @Transactional(readOnly = true)
    public UserResponse getCurrentUserProfile() {
        return userMapper.toResponse(getCurrentUser());
    }

    private User getCurrentUser() {
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        return userDetailsService.loadEntityByEmail(email);
    }

    private AuthTokenResponse buildAuthResponse(User user, String deviceInfo) {
        String accessToken = jwtTokenProvider.generateAccessToken(user.getId(), user.getEmail());
        String rawRefreshToken = tokenHasher.generateRawToken();
        String refreshTokenHash = tokenHasher.hash(rawRefreshToken);

        RefreshToken refreshToken = RefreshToken.builder()
                .user(user)
                .tokenHash(refreshTokenHash)
                .deviceInfo(deviceInfo)
                .expiresAt(Instant.now().plus(jwtProperties.getRefreshExpirationDays(), ChronoUnit.DAYS))
                .build();
        refreshTokenRepository.save(refreshToken);

        return AuthTokenResponse.builder()
                .accessToken(accessToken)
                .refreshToken(rawRefreshToken)
                .tokenType("Bearer")
                .expiresInSeconds(jwtTokenProvider.getAccessExpirationSeconds())
                .user(userMapper.toResponse(user))
                .build();
    }
}

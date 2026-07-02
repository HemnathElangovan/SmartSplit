package com.smartsplit.auth.service;

import com.smartsplit.auth.config.JwtProperties;
import com.smartsplit.auth.config.PasswordResetProperties;
import com.smartsplit.auth.dto.request.ForgotPasswordRequest;
import com.smartsplit.auth.dto.request.LoginRequest;
import com.smartsplit.auth.dto.request.RegisterRequest;
import com.smartsplit.auth.dto.response.AuthTokenResponse;
import com.smartsplit.auth.entity.PasswordResetToken;
import com.smartsplit.auth.entity.User;
import com.smartsplit.auth.entity.UserStatus;
import com.smartsplit.auth.mapper.UserMapper;
import com.smartsplit.auth.mapper.UserMapperImpl;
import com.smartsplit.auth.repository.PasswordResetTokenRepository;
import com.smartsplit.auth.repository.RefreshTokenRepository;
import com.smartsplit.auth.repository.UserRepository;
import com.smartsplit.auth.security.CustomUserDetailsService;
import com.smartsplit.auth.security.JwtTokenProvider;
import com.smartsplit.auth.security.TokenHasher;
import com.smartsplit.common.exception.BusinessException;
import com.smartsplit.common.exception.ErrorCode;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class AuthServiceTest {

    @Mock
    private UserRepository userRepository;
    @Mock
    private RefreshTokenRepository refreshTokenRepository;
    @Mock
    private PasswordResetTokenRepository passwordResetTokenRepository;
    @Mock
    private EmailService emailService;

    private final PasswordEncoder passwordEncoder = new BCryptPasswordEncoder(12);
    private final TokenHasher tokenHasher = new TokenHasher();
    private final UserMapper userMapper = new UserMapperImpl();

    private AuthService authService;

    @BeforeEach
    void setUp() {
        JwtProperties jwtProperties = new JwtProperties();
        jwtProperties.setSecret("test-secret-key-with-at-least-32-characters-long");
        jwtProperties.setIssuer("smartsplit-test");
        jwtProperties.setAccessExpirationMinutes(15);
        jwtProperties.setRefreshExpirationDays(7);

        JwtTokenProvider jwtTokenProvider = new JwtTokenProvider(jwtProperties);
        CustomUserDetailsService userDetailsService = new CustomUserDetailsService(userRepository);
        UsernameGenerator usernameGenerator = new UsernameGenerator(userRepository);
        PasswordResetProperties passwordResetProperties = new PasswordResetProperties();
        passwordResetProperties.setFrontendBaseUrl("http://localhost:61798");
        passwordResetProperties.setExpiryHours(1);

        authService = new AuthService(
                userRepository,
                refreshTokenRepository,
                passwordResetTokenRepository,
                passwordEncoder,
                jwtTokenProvider,
                tokenHasher,
                userMapper,
                userDetailsService,
                jwtProperties,
                usernameGenerator,
                passwordResetProperties,
                emailService
        );
    }

    @Test
    void register_shouldCreateUserAndReturnTokens() {
        RegisterRequest request = new RegisterRequest();
        request.setEmail("user@example.com");
        request.setPassword("Password123!");
        request.setDisplayName("Test User");

        when(userRepository.existsByEmail("user@example.com")).thenReturn(false);
        when(userRepository.existsByUsername(any())).thenReturn(false);
        when(userRepository.save(any(User.class))).thenAnswer(invocation -> {
            User user = invocation.getArgument(0);
            user.setId("user-id-1");
            return user;
        });

        AuthTokenResponse response = authService.register(request);

        assertThat(response.getAccessToken()).isNotBlank();
        assertThat(response.getRefreshToken()).isNotBlank();
        assertThat(response.getUser().getEmail()).isEqualTo("user@example.com");
        verify(refreshTokenRepository).save(any());
    }

    @Test
    void register_shouldRejectDuplicateEmail() {
        RegisterRequest request = new RegisterRequest();
        request.setEmail("existing@example.com");
        request.setPassword("Password123!");
        request.setDisplayName("Test User");

        when(userRepository.existsByEmail("existing@example.com")).thenReturn(true);

        assertThatThrownBy(() -> authService.register(request))
                .isInstanceOf(BusinessException.class)
                .extracting(ex -> ((BusinessException) ex).getErrorCode())
                .isEqualTo(ErrorCode.AUTH_EMAIL_ALREADY_EXISTS);
    }

    @Test
    void login_shouldReturnTokensForValidCredentials() {
        String encodedPassword = passwordEncoder.encode("Password123!");
        User user = User.builder()
                .id("user-id-1")
                .email("user@example.com")
                .passwordHash(encodedPassword)
                .displayName("Test User")
                .status(UserStatus.ACTIVE)
                .build();

        LoginRequest request = new LoginRequest();
        request.setEmail("user@example.com");
        request.setPassword("Password123!");

        when(userRepository.findByEmail("user@example.com")).thenReturn(Optional.of(user));
        when(userRepository.save(any(User.class))).thenReturn(user);

        AuthTokenResponse response = authService.login(request);

        assertThat(response.getAccessToken()).isNotBlank();
        assertThat(response.getRefreshToken()).isNotBlank();

        ArgumentCaptor<User> userCaptor = ArgumentCaptor.forClass(User.class);
        verify(userRepository).save(userCaptor.capture());
        assertThat(userCaptor.getValue().getLastLoginAt()).isNotNull();
    }

    @Test
    void forgotPassword_shouldStoreTokenAndSendResetEmail() {
        User user = User.builder()
                .id("user-id-1")
                .email("user@example.com")
                .displayName("Test User")
                .status(UserStatus.ACTIVE)
                .build();

        ForgotPasswordRequest request = new ForgotPasswordRequest();
        request.setEmail("user@example.com");

        when(userRepository.findByEmail("user@example.com")).thenReturn(Optional.of(user));

        authService.forgotPassword(request);

        ArgumentCaptor<PasswordResetToken> tokenCaptor = ArgumentCaptor.forClass(PasswordResetToken.class);
        verify(passwordResetTokenRepository).save(tokenCaptor.capture());
        assertThat(tokenCaptor.getValue().getTokenHash()).isNotBlank();
        assertThat(tokenCaptor.getValue().getExpiresAt()).isNotNull();

        ArgumentCaptor<String> emailCaptor = ArgumentCaptor.forClass(String.class);
        ArgumentCaptor<String> nameCaptor = ArgumentCaptor.forClass(String.class);
        ArgumentCaptor<String> rawTokenCaptor = ArgumentCaptor.forClass(String.class);
        verify(emailService).sendResetEmail(
                emailCaptor.capture(),
                nameCaptor.capture(),
                rawTokenCaptor.capture()
        );
        assertThat(emailCaptor.getValue()).isEqualTo("user@example.com");
        assertThat(nameCaptor.getValue()).isEqualTo("Test User");
        assertThat(rawTokenCaptor.getValue()).isNotBlank();
    }

    @Test
    void login_shouldRejectInvalidPassword() {
        User user = User.builder()
                .id("user-id-1")
                .email("user@example.com")
                .passwordHash(passwordEncoder.encode("Password123!"))
                .displayName("Test User")
                .status(UserStatus.ACTIVE)
                .build();

        LoginRequest request = new LoginRequest();
        request.setEmail("user@example.com");
        request.setPassword("WrongPassword!");

        when(userRepository.findByEmail("user@example.com")).thenReturn(Optional.of(user));

        assertThatThrownBy(() -> authService.login(request))
                .isInstanceOf(BusinessException.class)
                .extracting(ex -> ((BusinessException) ex).getErrorCode())
                .isEqualTo(ErrorCode.AUTH_INVALID_CREDENTIALS);
    }
}

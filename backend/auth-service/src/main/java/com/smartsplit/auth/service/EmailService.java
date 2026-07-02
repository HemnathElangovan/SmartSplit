package com.smartsplit.auth.service;

import com.smartsplit.auth.config.MailProperties;
import com.smartsplit.auth.config.PasswordResetProperties;
import jakarta.mail.MessagingException;
import jakarta.mail.internet.MimeMessage;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.mail.MailException;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;

@Slf4j
@Service
@RequiredArgsConstructor
public class EmailService {

    private final JavaMailSender mailSender;
    private final MailProperties mailProperties;
    private final PasswordResetProperties passwordResetProperties;

    public void sendResetEmail(String toEmail, String displayName, String rawToken) {
        String resetLink = passwordResetProperties.buildResetLink(rawToken);

        if (!mailProperties.isEnabled()) {
            log.info("[DEV] Password reset link for {}: {}", toEmail, resetLink);
            return;
        }

        try {
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");

            helper.setFrom(mailProperties.getFrom());
            helper.setTo(toEmail);
            helper.setSubject("Reset your SmartSplit password");
            helper.setText(buildResetEmailBody(displayName, resetLink), true);

            mailSender.send(message);
            log.info("Password reset email sent to {}", toEmail);
        } catch (MessagingException | MailException ex) {
            log.error("Failed to send password reset email to {}", toEmail, ex);
        }
    }

    private String buildResetEmailBody(String displayName, String resetLink) {
        String greeting = displayName != null && !displayName.isBlank()
                ? "Hi " + displayName + ","
                : "Hi,";

        return """
                <p>%s</p>
                <p>We received a request to reset your SmartSplit password.</p>
                <p><a href="%s">Reset your password</a></p>
                <p>This link expires in %d hour(s). If you did not request a password reset, you can ignore this email.</p>
                <p>If the button does not work, copy and paste this URL into your browser:</p>
                <p>%s</p>
                """.formatted(greeting, resetLink, passwordResetProperties.getExpiryHours(), resetLink);
    }
}

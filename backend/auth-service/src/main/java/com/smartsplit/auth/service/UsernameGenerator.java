package com.smartsplit.auth.service;

import com.smartsplit.auth.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
public class UsernameGenerator {

    private final UserRepository userRepository;

    public String generateUnique(String email, String displayName) {
        String base = toSlug(displayName);
        if (base.isBlank()) {
            int at = email.indexOf('@');
            base = toSlug(at > 0 ? email.substring(0, at) : email);
        }
        if (base.isBlank()) {
            base = "user";
        }
        base = base.length() > 40 ? base.substring(0, 40) : base;

        String candidate = base;
        int suffix = 0;
        while (userRepository.existsByUsername(candidate)) {
            suffix++;
            candidate = base + suffix;
        }
        return candidate;
    }

    private String toSlug(String value) {
        if (value == null) {
            return "";
        }
        return value.toLowerCase().replaceAll("[^a-z0-9]", "");
    }
}

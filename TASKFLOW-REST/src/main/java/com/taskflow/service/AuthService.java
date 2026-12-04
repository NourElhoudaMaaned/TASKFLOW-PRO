
package com.taskflow.service;

import com.taskflow.model.User;
import com.taskflow.repository.UserRepository;
import com.taskflow.security.JwtUtil;
import com.taskflow.security.PasswordUtil;

public class AuthService {

    private final UserRepository userRepository;

    public AuthService() {
        this.userRepository = new UserRepository();
    }

    public User register(String username, String email, String password)
            throws Exception {

        // Validate username
        if (username == null || username.trim().isEmpty()) {
            throw new IllegalArgumentException("Username is required.");
        }

        // Validate email
        if (email == null || email.trim().isEmpty()
                || !email.matches("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$")) {
            throw new IllegalArgumentException("A valid email is required.");
        }

        // Validate password
        if (password == null || password.length() < 8) {
            throw new IllegalArgumentException(
                    "Password must contain at least 8 characters."
            );
        }

        String normalizedEmail = email.trim().toLowerCase();

        // Check duplicate email
        if (userRepository.emailExists(normalizedEmail)) {
            throw new IllegalArgumentException(
                    "An account with this email already exists."
            );
        }

        // Hash password
        String passwordHash = PasswordUtil.hashPassword(password);

        User user = new User();
        user.setUsername(username.trim());
        user.setEmail(normalizedEmail);
        user.setPasswordHash(passwordHash);

        return userRepository.create(user);
    }

    public AuthResult login(String email, String password)
            throws Exception {

        if (email == null || email.trim().isEmpty()
                || password == null || password.isEmpty()) {
            throw new IllegalArgumentException(
                    "Email and password are required."
            );
        }

        String normalizedEmail = email.trim().toLowerCase();

        User user = userRepository.findByEmail(normalizedEmail);

        if (user == null
                || !PasswordUtil.verifyPassword(
                password,
                user.getPasswordHash())) {

            throw new IllegalArgumentException(
                    "Invalid email or password."
            );
        }

        String token = JwtUtil.generateToken(
                user.getId(),
                user.getEmail()
        );

        return new AuthResult(user, token);
    }

    public static class AuthResult {

        private final User user;
        private final String token;

        public AuthResult(User user, String token) {
            this.user = user;
            this.token = token;
        }

        public User getUser() {
            return user;
        }

        public String getToken() {
            return token;
        }
    }
}

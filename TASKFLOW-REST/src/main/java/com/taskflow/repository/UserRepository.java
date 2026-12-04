
package com.taskflow.repository;

import com.taskflow.config.PostgreSQLConfig;
import com.taskflow.model.User;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;

public class UserRepository {

    public User findByEmail(String email) throws Exception {

        String sql = "SELECT id, username, email, password_hash, created_at, updated_at "
                + "FROM users WHERE email = ?";

        try (Connection connection = PostgreSQLConfig.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setString(1, email);

            try (ResultSet result = statement.executeQuery()) {

                if (result.next()) {
                    User user = new User();

                    user.setId(result.getInt("id"));
                    user.setUsername(result.getString("username"));
                    user.setEmail(result.getString("email"));
                    user.setPasswordHash(result.getString("password_hash"));
                    user.setCreatedAt(result.getTimestamp("created_at"));
                    user.setUpdatedAt(result.getTimestamp("updated_at"));

                    return user;
                }
            }
        }

        return null;
    }

    public User create(User user) throws Exception {

        String sql = "INSERT INTO users (username, email, password_hash) "
                + "VALUES (?, ?, ?)";

        try (Connection connection = PostgreSQLConfig.getConnection();
             PreparedStatement statement = connection.prepareStatement(
                     sql, Statement.RETURN_GENERATED_KEYS)) {

            statement.setString(1, user.getUsername());
            statement.setString(2, user.getEmail());
            statement.setString(3, user.getPasswordHash());

            int affectedRows = statement.executeUpdate();

            if (affectedRows == 0) {
                throw new Exception("Creating user failed.");
            }

            try (ResultSet keys = statement.getGeneratedKeys()) {

                if (keys.next()) {
                    user.setId(keys.getInt(1));
                } else {
                    throw new Exception("Creating user failed: no ID returned.");
                }
            }
        }

        return user;
    }

    public boolean emailExists(String email) throws Exception {
        return findByEmail(email) != null;
    }
}

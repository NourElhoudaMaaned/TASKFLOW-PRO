
package com.taskflow.repository;

import com.taskflow.config.PostgreSQLConfig;
import com.taskflow.model.Task;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;

public class TaskRepository {

    // CREATE TASK
    public Task createTask(Task task) throws SQLException {

        String sql = "INSERT INTO tasks " +
                "(title, description, category, priority, status, " +
                "due_date, owner_id, created_at, updated_at) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)";

        try (Connection connection = PostgreSQLConfig.getConnection();
             PreparedStatement statement = connection.prepareStatement(
                     sql, Statement.RETURN_GENERATED_KEYS)) {

            statement.setString(1, task.getTitle());
            statement.setString(2, task.getDescription());
            statement.setString(3, task.getCategory());
            statement.setString(4, task.getPriority());
            statement.setString(5, task.getStatus());

            if (task.getDueDate() != null) {
                LocalDate utcDate = Instant.ofEpochMilli(
                                task.getDueDate().getTime())
                        .atZone(ZoneOffset.UTC)
                        .toLocalDate();
                statement.setDate(
                        6,
                        java.sql.Date.valueOf(utcDate)
                );
            } else {
                statement.setNull(6, java.sql.Types.DATE);
            }

            statement.setInt(7, task.getOwnerId());

            statement.executeUpdate();

            try (ResultSet keys = statement.getGeneratedKeys()) {
                if (keys.next()) {
                    task.setId(String.valueOf(keys.getInt(1)));
                }
            }
        }

        return task;
    }

    // GET ALL TASKS OF ONE USER
    public List<Task> getAllTasks(int ownerId) throws SQLException {

        List<Task> tasks = new ArrayList<>();

        String sql = "SELECT * FROM tasks " +
                "WHERE owner_id = ? ORDER BY created_at DESC";

        try (Connection connection = PostgreSQLConfig.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, ownerId);

            try (ResultSet result = statement.executeQuery()) {
                while (result.next()) {
                    tasks.add(mapTask(result));
                }
            }
        }

        return tasks;
    }

    // GET TASK BY ID AND OWNER
    public Task getTaskById(int id, int ownerId) throws SQLException {

        String sql = "SELECT * FROM tasks WHERE id = ? AND owner_id = ?";

        try (Connection connection = PostgreSQLConfig.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, id);
            statement.setInt(2, ownerId);

            try (ResultSet result = statement.executeQuery()) {
                if (result.next()) {
                    return mapTask(result);
                }
            }
        }

        return null;
    }

    // UPDATE TASK OF ONE USER ONLY
    public boolean updateTask(
            int id, Task task, int ownerId) throws SQLException {

        String sql = "UPDATE tasks SET " +
                "title = ?, " +
                "description = ?, " +
                "category = ?, " +
                "priority = ?, " +
                "status = ?, " +
                "due_date = ?, " +
                "updated_at = CURRENT_TIMESTAMP " +
                "WHERE id = ? AND owner_id = ?";

        try (Connection connection = PostgreSQLConfig.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setString(1, task.getTitle());
            statement.setString(2, task.getDescription());
            statement.setString(3, task.getCategory());
            statement.setString(4, task.getPriority());
            statement.setString(5, task.getStatus());

            if (task.getDueDate() != null) {
                LocalDate utcDate = Instant.ofEpochMilli(
                                task.getDueDate().getTime())
                        .atZone(ZoneOffset.UTC)
                        .toLocalDate();
                statement.setDate(
                        6,
                        java.sql.Date.valueOf(utcDate)
                );
            } else {
                statement.setNull(6, java.sql.Types.DATE);
            }

            statement.setInt(7, id);
            statement.setInt(8, ownerId);

            return statement.executeUpdate() > 0;
        }
    }

    // DELETE TASK OF ONE USER ONLY
    public boolean deleteTask(int id, int ownerId) throws SQLException {

        String sql = "DELETE FROM tasks WHERE id = ? AND owner_id = ?";

        try (Connection connection = PostgreSQLConfig.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, id);
            statement.setInt(2, ownerId);

            return statement.executeUpdate() > 0;
        }
    }

    // MAP DATABASE ROW TO TASK
    private Task mapTask(ResultSet result) throws SQLException {

        Task task = new Task();

        task.setId(String.valueOf(result.getInt("id")));
        task.setTitle(result.getString("title"));
        task.setDescription(result.getString("description"));
        task.setCategory(result.getString("category"));
        task.setPriority(result.getString("priority"));
        task.setStatus(result.getString("status"));
        java.sql.Date sqlDueDate = result.getDate("due_date");
        task.setDueDate(
                sqlDueDate == null
                        ? null
                        : java.util.Date.from(
                                sqlDueDate.toLocalDate()
                                        .atStartOfDay(ZoneOffset.UTC)
                                        .toInstant()
                        )
        );
        task.setOwnerId(result.getInt("owner_id"));
        task.setCreatedAt(result.getTimestamp("created_at"));
        task.setUpdatedAt(result.getTimestamp("updated_at"));

        return task;
    }
}

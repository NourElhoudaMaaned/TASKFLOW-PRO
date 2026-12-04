
package com.taskflow.service;

import com.taskflow.model.Task;
import com.taskflow.repository.TaskRepository;

import java.sql.SQLException;
import java.util.List;

public class TaskService {

    private final TaskRepository taskRepository;

    public TaskService() {
        this.taskRepository = new TaskRepository();
    }

    // CREATE TASK
    public Task createTask(Task task, int ownerId) throws SQLException {

        if (ownerId <= 0) {
            throw new IllegalArgumentException("Invalid user identity");
        }

        validateTask(task);

        // Identity comes from the verified JWT, never from the client.
        task.setOwnerId(ownerId);

        if (task.getCategory() == null ||
                task.getCategory().trim().isEmpty()) {
            task.setCategory("General");
        }

        return taskRepository.createTask(task);
    }

    // GET ALL TASKS
    public List<Task> getAllTasks(int ownerId) throws SQLException {

        validateOwnerId(ownerId);

        return taskRepository.getAllTasks(ownerId);
    }

    // GET TASK BY ID
    public Task getTaskById(int id, int ownerId) throws SQLException {

        validateTaskId(id);
        validateOwnerId(ownerId);

        return taskRepository.getTaskById(id, ownerId);
    }

    // UPDATE TASK
    public boolean updateTask(
            int id, Task task, int ownerId) throws SQLException {

        validateTaskId(id);
        validateOwnerId(ownerId);
        validateTask(task);

        if (task.getCategory() == null ||
                task.getCategory().trim().isEmpty()) {
            task.setCategory("General");
        }

        // Prevent changing ownership through request JSON.
        task.setOwnerId(ownerId);

        return taskRepository.updateTask(id, task, ownerId);
    }

    // DELETE TASK
    public boolean deleteTask(int id, int ownerId) throws SQLException {

        validateTaskId(id);
        validateOwnerId(ownerId);

        return taskRepository.deleteTask(id, ownerId);
    }

    // VALIDATION
    private void validateTask(Task task) {

        if (task == null) {
            throw new IllegalArgumentException("Task cannot be null");
        }

        if (task.getTitle() == null ||
                task.getTitle().trim().isEmpty()) {
            throw new IllegalArgumentException("Task title is required");
        }

        if (task.getTitle().trim().length() > 150) {
            throw new IllegalArgumentException("Task title is too long");
        }

        if (!isValidPriority(task.getPriority())) {
            throw new IllegalArgumentException("Invalid task priority");
        }

        if (!isValidStatus(task.getStatus())) {
            throw new IllegalArgumentException("Invalid task status");
        }
    }

    private void validateTaskId(int id) {
        if (id <= 0) {
            throw new IllegalArgumentException("Invalid task ID");
        }
    }

    private void validateOwnerId(int ownerId) {
        if (ownerId <= 0) {
            throw new IllegalArgumentException("Invalid user identity");
        }
    }

    private boolean isValidPriority(String priority) {
        return "HIGH".equals(priority)
                || "MEDIUM".equals(priority)
                || "LOW".equals(priority);
    }

    private boolean isValidStatus(String status) {
        return "TODO".equals(status)
                || "IN_PROGRESS".equals(status)
                || "DONE".equals(status);
    }
}

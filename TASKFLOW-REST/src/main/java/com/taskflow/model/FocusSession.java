
package com.taskflow.model;

import java.util.Date;

public class FocusSession {

    private String id;
    private String userId;
    private String taskId;
    private int duration;
    private boolean completed;
    private Date completedAt;

    public FocusSession() {
    }

    public FocusSession(String userId, String taskId, int duration) {
        this.userId = userId;
        this.taskId = taskId;
        this.duration = duration;
        this.completed = false;
    }

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getUserId() {
        return userId;
    }

    public void setUserId(String userId) {
        this.userId = userId;
    }

    public String getTaskId() {
        return taskId;
    }

    public void setTaskId(String taskId) {
        this.taskId = taskId;
    }

    public int getDuration() {
        return duration;
    }

    public void setDuration(int duration) {
        this.duration = duration;
    }

    public boolean isCompleted() {
        return completed;
    }

    public void setCompleted(boolean completed) {
        this.completed = completed;
    }

    public Date getCompletedAt() {
        return completedAt;
    }

    public void setCompletedAt(Date completedAt) {
        this.completedAt = completedAt;
    }
}

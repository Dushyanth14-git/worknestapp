package com.worknest.model;

import javax.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "task_assignments")
public class TaskAssignment {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "task_id", nullable = false)
    private Task task;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(nullable = false)
    private LocalDateTime assignedAt = LocalDateTime.now();

    @Column(nullable = false)
    private boolean isPrimaryAssignee = false;

    // Default constructor
    public TaskAssignment() {}

    // Constructor with task and user
    public TaskAssignment(Task task, User user) {
        this.task = task;
        this.user = user;
    }

    // Constructor with task, user and primary flag
    public TaskAssignment(Task task, User user, boolean isPrimaryAssignee) {
        this.task = task;
        this.user = user;
        this.isPrimaryAssignee = isPrimaryAssignee;
    }

    // Getters and Setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Task getTask() { return task; }
    public void setTask(Task task) { this.task = task; }

    public User getUser() { return user; }
    public void setUser(User user) { this.user = user; }

    public LocalDateTime getAssignedAt() { return assignedAt; }
    public void setAssignedAt(LocalDateTime assignedAt) { this.assignedAt = assignedAt; }

    public boolean isPrimaryAssignee() { return isPrimaryAssignee; }
    public void setPrimaryAssignee(boolean primaryAssignee) { isPrimaryAssignee = primaryAssignee; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        TaskAssignment that = (TaskAssignment) o;
        return task.getId().equals(that.task.getId()) && user.getId().equals(that.user.getId());
    }

    @Override
    public int hashCode() {
        return task.getId().hashCode() * 31 + user.getId().hashCode();
    }
}

package com.worknest.service;

import com.worknest.model.Task;
import com.worknest.model.TaskStatus;
import com.worknest.model.User;

import java.util.List;
import java.time.LocalDate;

public interface TaskService {
	Task createTask(String title, String description, List<Long> assigneeIds, LocalDate startDate, LocalDate dueDate);
	List<Task> listTasksForAssignee(Long userId);
	Task updateStatus(Long taskId, TaskStatus status);
	Task findById(Long id);
	List<Task> listAllTasks();
	Task updateTask(Long taskId, String title, String description, List<Long> assigneeIds, LocalDate startDate, LocalDate dueDate, TaskStatus status);
	void deleteTask(Long taskId);
	void deleteAllTasks();
	
	// Methods for managing assignments
	void addAssigneeToTask(Long taskId, Long userId);
	void removeAssigneeFromTask(Long taskId, Long userId);
	void setPrimaryAssignee(Long taskId, Long userId);
	List<User> getTaskAssignees(Long taskId);
	
	// Task reassignment methods
	boolean reassignTask(Long taskId, Long fromUserId, Long toUserId);
	boolean reassignTaskToTeam(Long taskId, List<Long> teamMemberIds);
}


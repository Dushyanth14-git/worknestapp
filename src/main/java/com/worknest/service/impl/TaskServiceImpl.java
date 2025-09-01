package com.worknest.service.impl;

import com.worknest.model.Task;
import com.worknest.model.TaskStatus;
import com.worknest.model.User;
import com.worknest.model.TaskAssignment;
import com.worknest.repository.TaskRepository;
import com.worknest.repository.UserRepository;
import com.worknest.repository.TaskAssignmentRepository;
import com.worknest.service.TaskService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Set;
import java.util.HashSet;
import java.time.LocalDate;

@Service
@Transactional
public class TaskServiceImpl implements TaskService {

	@Autowired
	private TaskRepository taskRepository;

	@Autowired
	private UserRepository userRepository;

	@Autowired
	private TaskAssignmentRepository taskAssignmentRepository;

	@Override
	public Task createTask(String title, String description, List<Long> assigneeIds, LocalDate startDate, LocalDate dueDate) {
		Task t = new Task();
		t.setTitle(title);
		t.setDescription(description);
		t.setStartDate(startDate);
		t.setDueDate(dueDate);
		
		// Save the task first
		Long id = taskRepository.save(t);
		t.setId(id);
		
		// Create assignments for all assignees
		if (assigneeIds != null && !assigneeIds.isEmpty()) {
			Set<TaskAssignment> assignments = new HashSet<>();
			for (int i = 0; i < assigneeIds.size(); i++) {
				Long userId = assigneeIds.get(i);
				User user = userRepository.findById(userId);
				if (user != null) {
					// First assignee is primary
					boolean isPrimary = (i == 0);
					TaskAssignment assignment = new TaskAssignment(t, user, isPrimary);
					assignments.add(assignment);
				}
			}
			t.setAssignments(assignments);
			
			// Save all assignments
			for (TaskAssignment assignment : assignments) {
				taskAssignmentRepository.save(assignment);
			}
		}
		
		return t;
	}

	@Override
	public List<Task> listTasksForAssignee(Long userId) {
		return taskRepository.findByAssigneeId(userId);
	}

	@Override
	public Task updateStatus(Long taskId, TaskStatus status) {
		Task t = taskRepository.findById(taskId);
		t.setStatus(status);
		taskRepository.update(t);
		return t;
	}

	@Override
	public Task findById(Long id) {
		return taskRepository.findById(id);
	}

	@Override
	public List<Task> listAllTasks() {
		return taskRepository.findAll();
	}

	@Override
	public Task updateTask(Long taskId, String title, String description, List<Long> assigneeIds, LocalDate startDate, LocalDate dueDate, TaskStatus status) {
		Task t = taskRepository.findById(taskId);
		if (t == null) {
			return null;
		}
		if (title != null && !title.trim().isEmpty()) t.setTitle(title);
		if (description != null) t.setDescription(description);
		if (assigneeIds != null && !assigneeIds.isEmpty()) {
			// Remove existing assignments
			taskAssignmentRepository.deleteByTaskId(taskId);
			
			// Create new assignments
			Set<TaskAssignment> assignments = new HashSet<>();
			for (int i = 0; i < assigneeIds.size(); i++) {
				Long userId = assigneeIds.get(i);
				User user = userRepository.findById(userId);
				if (user != null) {
					// First assignee is primary
					boolean isPrimary = (i == 0);
					TaskAssignment assignment = new TaskAssignment(t, user, isPrimary);
					assignments.add(assignment);
					taskAssignmentRepository.save(assignment);
				}
			}
			t.setAssignments(assignments);
		}
		t.setStartDate(startDate);
		t.setDueDate(dueDate);
		if (status != null) t.setStatus(status);
		taskRepository.update(t);
		return t;
	}

	@Override
	public void deleteTask(Long taskId) {
		Task t = taskRepository.findById(taskId);
		if (t != null) {
			taskRepository.delete(t);
		}
	}

	@Override
	public void deleteAllTasks() {
		for (Task t : taskRepository.findAll()) {
			taskRepository.delete(t);
		}
	}

	// New methods for managing assignments
	@Override
	public void addAssigneeToTask(Long taskId, Long userId) {
		Task task = taskRepository.findById(taskId);
		User user = userRepository.findById(userId);
		if (task != null && user != null) {
			// Check if assignment already exists
			boolean exists = task.getAssignments().stream()
				.anyMatch(assignment -> assignment.getUser().getId().equals(userId));
			if (!exists) {
				TaskAssignment assignment = new TaskAssignment(task, user, false);
				taskAssignmentRepository.save(assignment);
			}
		}
	}

	@Override
	public void removeAssigneeFromTask(Long taskId, Long userId) {
		Task task = taskRepository.findById(taskId);
		User user = userRepository.findById(userId);
		if (task != null && user != null) {
			taskAssignmentRepository.deleteByTaskAndUser(task, user);
		}
	}

	@Override
	public void setPrimaryAssignee(Long taskId, Long userId) {
		Task task = taskRepository.findById(taskId);
		User user = userRepository.findById(userId);
		if (task != null && user != null) {
			// Remove primary flag from all assignments
			for (TaskAssignment assignment : task.getAssignments()) {
				assignment.setPrimaryAssignee(false);
				taskAssignmentRepository.update(assignment);
			}
			
			// Set primary flag for the specified user
			TaskAssignment primaryAssignment = task.getAssignments().stream()
				.filter(assignment -> assignment.getUser().getId().equals(userId))
				.findFirst()
				.orElse(null);
			
			if (primaryAssignment != null) {
				primaryAssignment.setPrimaryAssignee(true);
				taskAssignmentRepository.update(primaryAssignment);
			}
		}
	}

	@Override
	public List<User> getTaskAssignees(Long taskId) {
		Task task = taskRepository.findById(taskId);
		if (task != null) {
			return task.getAllAssignees().stream().collect(java.util.stream.Collectors.toList());
		}
		return new java.util.ArrayList<>();
	}
}


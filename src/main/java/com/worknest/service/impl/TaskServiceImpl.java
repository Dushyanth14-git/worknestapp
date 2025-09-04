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
import java.util.ArrayList;
import java.time.LocalDate;
import java.time.LocalDateTime;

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
		return new ArrayList<>();
	}
	
	@Override
	@Transactional
	public boolean reassignTask(Long taskId, Long fromUserId, Long toUserId) {
		Task task = taskRepository.findById(taskId);
		User fromUser = userRepository.findById(fromUserId);
		User toUser = userRepository.findById(toUserId);
		
		if (task == null || fromUser == null || toUser == null) {
			return false;
		}
		
		// Check if the fromUser is assigned to the task
		boolean isFromUserAssigned = task.isAssignedTo(fromUserId);
		if (!isFromUserAssigned) {
			return false;
		}
		
		// Check if the toUser is already assigned to the task
		boolean isToUserAssigned = task.isAssignedTo(toUserId);
		if (isToUserAssigned) {
			// If toUser is already assigned, we just need to potentially update primary assignee status
			boolean wasFromUserPrimary = false;
			
			// Find the fromUser's assignment
			TaskAssignment fromAssignment = task.getAssignments().stream()
				.filter(a -> a.getUser().getId().equals(fromUserId))
				.findFirst()
				.orElse(null);
			
			if (fromAssignment != null) {
				wasFromUserPrimary = fromAssignment.isPrimaryAssignee();
				// Remove the fromUser's assignment
				taskAssignmentRepository.delete(fromAssignment);
				task.getAssignments().remove(fromAssignment);
			}
			
			// If fromUser was primary, make toUser primary
			if (wasFromUserPrimary) {
				setPrimaryAssignee(taskId, toUserId);
			}
			
			return true;
		} else {
			// If toUser is not assigned, we need to create a new assignment
			boolean wasFromUserPrimary = false;
			
			// Find the fromUser's assignment
			TaskAssignment fromAssignment = task.getAssignments().stream()
				.filter(a -> a.getUser().getId().equals(fromUserId))
				.findFirst()
				.orElse(null);
			
			if (fromAssignment != null) {
				wasFromUserPrimary = fromAssignment.isPrimaryAssignee();
				// Remove the fromUser's assignment
				taskAssignmentRepository.delete(fromAssignment);
				task.getAssignments().remove(fromAssignment);
			}
			
			// Create a new assignment for toUser
			TaskAssignment newAssignment = new TaskAssignment(task, toUser, wasFromUserPrimary);
			taskAssignmentRepository.save(newAssignment);
			task.getAssignments().add(newAssignment);
			
			return true;
		}
	}
	
	@Override
	@Transactional
	public boolean reassignTaskToTeam(Long taskId, List<Long> teamMemberIds) {
		if (teamMemberIds == null || teamMemberIds.isEmpty()) {
			return false;
		}
		
		Task task = taskRepository.findById(taskId);
		if (task == null) {
			return false;
		}
		
		// Remove all existing assignments
		taskAssignmentRepository.deleteByTaskId(taskId);
		task.getAssignments().clear();
		
		// Create new assignments for all team members
		Set<TaskAssignment> newAssignments = new HashSet<>();
		for (int i = 0; i < teamMemberIds.size(); i++) {
			Long userId = teamMemberIds.get(i);
			User user = userRepository.findById(userId);
			if (user != null) {
				// First user in the list becomes the primary assignee
				boolean isPrimary = (i == 0);
				TaskAssignment assignment = new TaskAssignment(task, user, isPrimary);
				assignment.setAssignedAt(LocalDateTime.now());
				taskAssignmentRepository.save(assignment);
				newAssignments.add(assignment);
			}
		}
		
		task.setAssignments(newAssignments);
		taskRepository.update(task);
		
		return true;
	}
}


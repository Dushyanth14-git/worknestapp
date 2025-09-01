package com.worknest.config;

import com.worknest.model.Task;
import com.worknest.model.TaskStatus;
import com.worknest.model.User;
import com.worknest.model.UserRole;
import com.worknest.repository.TaskRepository;
import com.worknest.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.ApplicationListener;
import org.springframework.context.event.ContextRefreshedEvent;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;

@Component
public class DataInitializer implements ApplicationListener<ContextRefreshedEvent> {

	@Autowired
	private UserRepository userRepository;
	
	@Autowired
	private TaskRepository taskRepository;
	
	@Autowired
	private com.worknest.repository.TaskAssignmentRepository taskAssignmentRepository;

	@Override
	@Transactional
	public void onApplicationEvent(ContextRefreshedEvent event) {
		// Only run for the root application context, not for child contexts
		if (event.getApplicationContext().getParent() == null) {
			initializeData();
		}
	}
	
	@Transactional
	private void initializeData() {
		try {
			// Upsert demo users so credentials are always as expected
			User admin = userRepository.findByUsername("admin");
			if (admin == null) {
				admin = new User();
				admin.setUsername("admin");
				admin.setRole(UserRole.ADMIN);
				admin.setPassword("admin");
				userRepository.save(admin);
			} else {
				admin.setPassword("admin");
				admin.setRole(UserRole.ADMIN);
				userRepository.update(admin);
			}
			
			User user = userRepository.findByUsername("user");
			if (user == null) {
				user = new User();
				user.setUsername("user");
				user.setRole(UserRole.USER);
				user.setPassword("user");
				userRepository.save(user);
			} else {
				user.setPassword("user");
				user.setRole(UserRole.USER);
				userRepository.update(user);
			}
			
			// Do not create sample tasks; leave task list empty by default
		} catch (Exception e) {
			// Log the error but don't fail the application startup
			System.err.println("Failed to initialize data: " + e.getMessage());
		}
	}
	
	private void createSampleTasks(User admin, User user) {
		// Task 1 - Completed task (assigned to user only)
		Task task1 = new Task();
		task1.setTitle("Complete Project Setup");
		task1.setDescription("Set up the development environment and configure all necessary tools");
		task1.setStatus(TaskStatus.COMPLETED);
		task1.setStartDate(LocalDate.now().minusDays(5));
		task1.setDueDate(LocalDate.now().minusDays(2));
		Long task1Id = taskRepository.save(task1);
		task1.setId(task1Id);
		
		// Create assignment for task1
		com.worknest.model.TaskAssignment assignment1 = new com.worknest.model.TaskAssignment(task1, user, true);
		taskAssignmentRepository.save(assignment1);
		
		// Task 2 - In Progress task (assigned to both admin and user)
		Task task2 = new Task();
		task2.setTitle("Design User Interface");
		task2.setDescription("Create wireframes and mockups for the new user interface");
		task2.setStatus(TaskStatus.IN_PROGRESS);
		task2.setStartDate(LocalDate.now().minusDays(3));
		task2.setDueDate(LocalDate.now().plusDays(5));
		Long task2Id = taskRepository.save(task2);
		task2.setId(task2Id);
		
		// Create assignments for task2 (admin is primary, user is secondary)
		com.worknest.model.TaskAssignment assignment2a = new com.worknest.model.TaskAssignment(task2, admin, true);
		com.worknest.model.TaskAssignment assignment2u = new com.worknest.model.TaskAssignment(task2, user, false);
		taskAssignmentRepository.save(assignment2a);
		taskAssignmentRepository.save(assignment2u);
		
		// Task 3 - Pending task (assigned to user only)
		Task task3 = new Task();
		task3.setTitle("Write Documentation");
		task3.setDescription("Create comprehensive documentation for the project");
		task3.setStatus(TaskStatus.PENDING);
		task3.setStartDate(LocalDate.now().plusDays(1));
		task3.setDueDate(LocalDate.now().plusDays(10));
		Long task3Id = taskRepository.save(task3);
		task3.setId(task3Id);
		
		// Create assignment for task3
		com.worknest.model.TaskAssignment assignment3 = new com.worknest.model.TaskAssignment(task3, user, true);
		taskAssignmentRepository.save(assignment3);
		
		// Task 4 - Admin task (assigned to admin only)
		Task task4 = new Task();
		task4.setTitle("Review Code Changes");
		task4.setDescription("Review and approve recent code changes from the development team");
		task4.setStatus(TaskStatus.PENDING);
		task4.setStartDate(LocalDate.now());
		task4.setDueDate(LocalDate.now().plusDays(3));
		Long task4Id = taskRepository.save(task4);
		task4.setId(task4Id);
		
		// Create assignment for task4
		com.worknest.model.TaskAssignment assignment4 = new com.worknest.model.TaskAssignment(task4, admin, true);
		taskAssignmentRepository.save(assignment4);
	}
}


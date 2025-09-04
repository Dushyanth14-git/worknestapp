package com.worknest.service;

import com.worknest.model.Task;
import com.worknest.model.TaskAssignment;
import com.worknest.model.TaskStatus;
import com.worknest.model.User;
import com.worknest.repository.TaskAssignmentRepository;
import com.worknest.repository.TaskRepository;
import com.worknest.repository.UserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.MockitoAnnotations;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

public class TaskServiceImplTest {

    @Mock
    private TaskRepository taskRepository;

    @Mock
    private UserRepository userRepository;

    @Mock
    private TaskAssignmentRepository taskAssignmentRepository;

    @InjectMocks
    private TaskServiceImpl taskService;

    private Task task;
    private User user1;
    private User user2;
    private User user3;
    private TaskAssignment assignment1;
    private TaskAssignment assignment2;

    @BeforeEach
    public void setup() {
        MockitoAnnotations.openMocks(this);

        // Create test users
        user1 = new User();
        user1.setId(1L);
        user1.setUsername("user1");

        user2 = new User();
        user2.setId(2L);
        user2.setUsername("user2");

        user3 = new User();
        user3.setId(3L);
        user3.setUsername("user3");

        // Create test task
        task = new Task();
        task.setId(1L);
        task.setTitle("Test Task");
        task.setDescription("Test Description");
        task.setStatus(TaskStatus.PENDING);
        task.setCreatedAt(LocalDateTime.now());
        task.setStartDate(LocalDate.now());
        task.setDueDate(LocalDate.now().plusDays(7));

        // Create test assignments
        assignment1 = new TaskAssignment();
        assignment1.setId(1L);
        assignment1.setTask(task);
        assignment1.setUser(user1);
        assignment1.setAssignedAt(LocalDateTime.now());
        assignment1.setPrimaryAssignee(true);

        assignment2 = new TaskAssignment();
        assignment2.setId(2L);
        assignment2.setTask(task);
        assignment2.setUser(user2);
        assignment2.setAssignedAt(LocalDateTime.now());
        assignment2.setPrimaryAssignee(false);

        // Setup repository mocks
        when(taskRepository.findById(1L)).thenReturn(Optional.of(task));
        when(userRepository.findById(1L)).thenReturn(Optional.of(user1));
        when(userRepository.findById(2L)).thenReturn(Optional.of(user2));
        when(userRepository.findById(3L)).thenReturn(Optional.of(user3));
    }

    @Test
    public void testReassignTask() {
        // Setup
        List<TaskAssignment> assignments = new ArrayList<>();
        assignments.add(assignment1);
        when(taskAssignmentRepository.findByTaskId(1L)).thenReturn(assignments);

        // Execute
        boolean result = taskService.reassignTask(1L, 1L, 3L);

        // Verify
        assertTrue(result);
        verify(taskAssignmentRepository).delete(assignment1);
        verify(taskAssignmentRepository).save(any(TaskAssignment.class));
    }

    @Test
    public void testReassignTaskToTeam() {
        // Setup
        List<TaskAssignment> assignments = new ArrayList<>();
        assignments.add(assignment1);
        assignments.add(assignment2);
        when(taskAssignmentRepository.findByTaskId(1L)).thenReturn(assignments);

        // Execute
        boolean result = taskService.reassignTaskToTeam(1L, Arrays.asList(2L, 3L));

        // Verify
        assertTrue(result);
        verify(taskAssignmentRepository).deleteAll(assignments);
        verify(taskAssignmentRepository, times(2)).save(any(TaskAssignment.class));
    }

    @Test
    public void testReassignTaskWithInvalidIds() {
        // Test with invalid task ID
        when(taskRepository.findById(999L)).thenReturn(Optional.empty());
        boolean result1 = taskService.reassignTask(999L, 1L, 2L);
        assertFalse(result1);

        // Test with invalid from user ID
        when(userRepository.findById(999L)).thenReturn(Optional.empty());
        boolean result2 = taskService.reassignTask(1L, 999L, 2L);
        assertFalse(result2);

        // Test with invalid to user ID
        boolean result3 = taskService.reassignTask(1L, 1L, 999L);
        assertFalse(result3);
    }

    @Test
    public void testReassignTaskToTeamWithInvalidIds() {
        // Test with invalid task ID
        when(taskRepository.findById(999L)).thenReturn(Optional.empty());
        boolean result1 = taskService.reassignTaskToTeam(999L, Arrays.asList(1L, 2L));
        assertFalse(result1);

        // Test with empty team members list
        boolean result2 = taskService.reassignTaskToTeam(1L, new ArrayList<>());
        assertFalse(result2);

        // Test with invalid team member ID
        boolean result3 = taskService.reassignTaskToTeam(1L, Arrays.asList(999L));
        assertFalse(result3);
    }
}
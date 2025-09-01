package com.worknest.repository;

import com.worknest.model.TaskAssignment;
import com.worknest.model.Task;
import com.worknest.model.User;

import java.util.List;

public interface TaskAssignmentRepository extends GenericDao<TaskAssignment, Long> {
    List<TaskAssignment> findByTask(Task task);
    List<TaskAssignment> findByUser(User user);
    List<TaskAssignment> findByUserId(Long userId);
    List<TaskAssignment> findByTaskId(Long taskId);
    void deleteByTaskAndUser(Task task, User user);
    void deleteByTaskId(Long taskId);
}

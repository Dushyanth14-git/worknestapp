package com.worknest.repository.impl;

import com.worknest.model.TaskAssignment;
import com.worknest.model.Task;
import com.worknest.model.User;
import com.worknest.repository.TaskAssignmentRepository;
import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class TaskAssignmentRepositoryImpl implements TaskAssignmentRepository {

    @Autowired
    private SessionFactory sessionFactory;

    private Session getCurrentSession() {
        return sessionFactory.getCurrentSession();
    }

    @Override
    public Long save(TaskAssignment entity) {
        return (Long) getCurrentSession().save(entity);
    }

    @Override
    public TaskAssignment findById(Long id) {
        return getCurrentSession().get(TaskAssignment.class, id);
    }

    @Override
    public List<TaskAssignment> findAll() {
        return getCurrentSession().createQuery("from TaskAssignment", TaskAssignment.class).list();
    }

    @Override
    public void update(TaskAssignment entity) {
        getCurrentSession().update(entity);
    }

    @Override
    public void delete(TaskAssignment entity) {
        getCurrentSession().delete(entity);
    }

    @Override
    public List<TaskAssignment> findByTask(Task task) {
        return getCurrentSession()
            .createQuery("from TaskAssignment where task = :task", TaskAssignment.class)
            .setParameter("task", task)
            .list();
    }

    @Override
    public List<TaskAssignment> findByUser(User user) {
        return getCurrentSession()
            .createQuery("from TaskAssignment where user = :user", TaskAssignment.class)
            .setParameter("user", user)
            .list();
    }

    @Override
    public List<TaskAssignment> findByUserId(Long userId) {
        return getCurrentSession()
            .createQuery("from TaskAssignment where user.id = :userId", TaskAssignment.class)
            .setParameter("userId", userId)
            .list();
    }

    @Override
    public List<TaskAssignment> findByTaskId(Long taskId) {
        return getCurrentSession()
            .createQuery("from TaskAssignment where task.id = :taskId", TaskAssignment.class)
            .setParameter("taskId", taskId)
            .list();
    }

    @Override
    public void deleteByTaskAndUser(Task task, User user) {
        getCurrentSession()
            .createQuery("delete from TaskAssignment where task = :task and user = :user")
            .setParameter("task", task)
            .setParameter("user", user)
            .executeUpdate();
    }

    @Override
    public void deleteByTaskId(Long taskId) {
        getCurrentSession()
            .createQuery("delete from TaskAssignment where task.id = :taskId")
            .setParameter("taskId", taskId)
            .executeUpdate();
    }
}

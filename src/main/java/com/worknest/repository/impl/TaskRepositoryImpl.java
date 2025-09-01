package com.worknest.repository.impl;

import com.worknest.model.Task;
import com.worknest.model.User;
import com.worknest.repository.TaskRepository;
import org.hibernate.query.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class TaskRepositoryImpl extends GenericDaoHibernate<Task, Long> implements TaskRepository {
	@Override
	public List<Task> findByAssignee(User assignee) {
		// This method is kept for backward compatibility but should be updated to use new relationship
		Query<Task> q = currentSession().createQuery(
			"select distinct t from Task t join t.assignments ta where ta.user = :assignee order by t.createdAt desc", 
			Task.class);
		q.setParameter("assignee", assignee);
		return q.list();
	}

	@Override
	public List<Task> findByAssigneeId(Long userId) {
		Query<Task> q = currentSession().createQuery(
			"select distinct t from Task t join t.assignments ta where ta.user.id = :userId order by t.createdAt desc", 
			Task.class);
		q.setParameter("userId", userId);
		return q.list();
	}
}


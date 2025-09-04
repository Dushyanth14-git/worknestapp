package com.worknest.controller;

import com.worknest.model.Task;
import com.worknest.model.TaskStatus;
import com.worknest.model.User;
import com.worknest.service.CommentService;
import com.worknest.service.TaskService;
import com.worknest.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;
import java.util.List;
import java.util.Map;
import java.util.HashMap;

@Controller
public class TaskController {

	@Autowired
	private TaskService taskService;

	@Autowired
	private CommentService commentService;
	
	@Autowired
	private UserService userService;

	private Long currentUserId(HttpSession session) {
		Object uid = session.getAttribute("userId");
		return uid == null ? null : (Long) uid;
	}

	@GetMapping("/tasks")
	public String myTasks(Model model, HttpSession session) {
		Long uid = currentUserId(session);
		System.out.println("TaskController: myTasks called, uid=" + uid);
		if (uid == null) return "redirect:/login";
		List<Task> tasks = taskService.listTasksForAssignee(uid);
		System.out.println("TaskController: found " + tasks.size() + " tasks for user " + uid);
		for (Task t : tasks) {
			User primaryAssignee = t.getPrimaryAssignee();
			System.out.println("TaskController: Task ID=" + t.getId() + ", Title=" + t.getTitle() + ", Primary Assignee=" + (primaryAssignee != null ? primaryAssignee.getId() : "null"));
		}
		model.addAttribute("tasks", tasks);
		model.addAttribute("statuses", TaskStatus.values());
		return "tasks";
	}

	@PostMapping("/tasks/{id}/status")
	public String updateStatus(@PathVariable("id") Long id,
	                          @RequestParam("status") String status,
	                          HttpSession session,
	                          RedirectAttributes redirectAttributes) {
		System.out.println("TaskController: updateStatus called for taskId=" + id + ", status=" + status);
		Long uid = currentUserId(session);
		System.out.println("TaskController: currentUserId from session=" + uid);
		if (uid == null) {
		    redirectAttributes.addFlashAttribute("errorMessage", "You must be logged in to update task status.");
		    return "redirect:/login";
		}
		Task task = taskService.findById(id);
		System.out.println("TaskController: found task=" + (task != null ? task.getTitle() : "null"));
		if (task == null) {
			System.out.println("TaskController: updateStatus task not found id=" + id);
			session.setAttribute("errorMessage", "Task not found.");
			return "redirect:/tasks";
		}
		// Check if user is assigned to this task
		if (!task.isAssignedTo(uid)) {
			System.out.println("TaskController: updateStatus rejected. uid=" + uid + ", taskId=" + id);
			session.setAttribute("errorMessage", "You can only update tasks assigned to you.");
			return "redirect:/tasks";
		}
		TaskStatus newStatus;
		try {
			newStatus = TaskStatus.valueOf(status);
			System.out.println("TaskController: parsed status=" + newStatus);
		} catch (IllegalArgumentException ex) {
			System.out.println("TaskController: invalid status '" + status + "'");
			session.setAttribute("errorMessage", "Invalid status.");
			return "redirect:/tasks";
		}
		if (newStatus == TaskStatus.DELAYED) {
			session.setAttribute("errorMessage", "Cannot set status to DELAYED manually.");
			return "redirect:/tasks";
		}
		try {
		    System.out.println("TaskController: calling taskService.updateStatus for taskId: " + id + ", new status: " + newStatus);
		    taskService.updateStatus(id, newStatus);
		    System.out.println("TaskController: status update completed successfully");
		    redirectAttributes.addFlashAttribute("successMessage", "Task status updated successfully!");
		} catch (Exception e) {
		    System.err.println("Error updating task status: " + e.getMessage());
		    e.printStackTrace();
		    redirectAttributes.addFlashAttribute("errorMessage", "Failed to update task status: " + e.getMessage());
		}
		return "redirect:/tasks";
	}

	@PostMapping("/tasks/{id}/reassign")
	public String reassignTask(@PathVariable("id") Long id,
	                          @RequestParam("fromUserId") Long fromUserId,
	                          @RequestParam("toUserId") Long toUserId,
	                          HttpSession session,
	                          RedirectAttributes redirectAttributes) {
		Long uid = currentUserId(session);
		if (uid == null) {
			redirectAttributes.addFlashAttribute("errorMessage", "You must be logged in to reassign tasks.");
			return "redirect:/login";
		}
		
		Task task = taskService.findById(id);
		if (task == null) {
			redirectAttributes.addFlashAttribute("errorMessage", "Task not found.");
			return "redirect:/tasks";
		}
		
		boolean success = taskService.reassignTask(id, fromUserId, toUserId);
		if (success) {
			redirectAttributes.addFlashAttribute("successMessage", "Task reassigned successfully!");
		} else {
			redirectAttributes.addFlashAttribute("errorMessage", "Failed to reassign task.");
		}
		
		return "redirect:/tasks";
	}
	
	@PostMapping("/tasks/{id}/reassign-team")
	public String reassignTaskToTeam(@PathVariable("id") Long id,
	                               @RequestParam("teamMemberIds") List<Long> teamMemberIds,
	                               HttpSession session,
	                               RedirectAttributes redirectAttributes) {
		Long uid = currentUserId(session);
		if (uid == null) {
			redirectAttributes.addFlashAttribute("errorMessage", "You must be logged in to reassign tasks.");
			return "redirect:/login";
		}
		
		Task task = taskService.findById(id);
		if (task == null) {
			redirectAttributes.addFlashAttribute("errorMessage", "Task not found.");
			return "redirect:/tasks";
		}
		
		boolean success = taskService.reassignTaskToTeam(id, teamMemberIds);
		if (success) {
			redirectAttributes.addFlashAttribute("successMessage", "Task reassigned to team successfully!");
		} else {
			redirectAttributes.addFlashAttribute("errorMessage", "Failed to reassign task to team.");
		}
		
		return "redirect:/tasks";
	}
	
	@GetMapping("/tasks/{id}/reassign-form")
	public String showReassignForm(@PathVariable("id") Long id, Model model, HttpSession session) {
		Long uid = currentUserId(session);
		if (uid == null) return "redirect:/login";
		
		Task task = taskService.findById(id);
		if (task == null) {
			model.addAttribute("errorMessage", "Task not found.");
			return "redirect:/tasks";
		}
		
		List<User> currentAssignees = taskService.getTaskAssignees(id);
		List<User> allUsers = userService.findAll();
		
		model.addAttribute("task", task);
		model.addAttribute("currentAssignees", currentAssignees);
		model.addAttribute("allUsers", allUsers);
		
		return "task_reassign";
	}
	
	@PostMapping("/tasks/{id}/comments")
	public String addComment(@PathVariable("id") Long id,
	                        @RequestParam("text") String text,
	                        HttpSession session) {
		Long uid = currentUserId(session);
		if (uid == null) return "redirect:/login";
		Task task = taskService.findById(id);
		if (task == null || !task.isAssignedTo(uid)) {
			return "redirect:/tasks";
		}
		commentService.addComment(id, uid, text);
		return "redirect:/tasks";
	}
}


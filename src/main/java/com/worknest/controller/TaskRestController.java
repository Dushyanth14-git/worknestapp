package com.worknest.controller;

import com.worknest.model.Task;
import com.worknest.service.TaskService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/tasks")
public class TaskRestController {

    @Autowired
    private TaskService taskService;
    
    @PostMapping("/{id}/reassign")
    public ResponseEntity<?> reassignTask(@PathVariable("id") Long id,
                                      @RequestBody Map<String, Long> payload) {
        Long fromUserId = payload.get("fromUserId");
        Long toUserId = payload.get("toUserId");
        
        boolean success = taskService.reassignTask(id, fromUserId, toUserId);
        
        Map<String, Object> response = new HashMap<>();
        if (success) {
            response.put("success", true);
            response.put("message", "Task reassigned successfully");
            return ResponseEntity.ok(response);
        } else {
            response.put("success", false);
            response.put("message", "Failed to reassign task");
            return ResponseEntity.badRequest().body(response);
        }
    }
    
    @PostMapping("/{id}/reassign-team")
    public ResponseEntity<?> reassignTaskToTeam(@PathVariable("id") Long id,
                                           @RequestBody Map<String, List<Long>> payload) {
        List<Long> teamMemberIds = payload.get("teamMemberIds");
        
        boolean success = taskService.reassignTaskToTeam(id, teamMemberIds);
        
        Map<String, Object> response = new HashMap<>();
        if (success) {
            response.put("success", true);
            response.put("message", "Task reassigned to team successfully");
            return ResponseEntity.ok(response);
        } else {
            response.put("success", false);
            response.put("message", "Failed to reassign task to team");
            return ResponseEntity.badRequest().body(response);
        }
    }
}
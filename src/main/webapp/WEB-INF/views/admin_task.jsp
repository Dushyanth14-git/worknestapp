<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Task Detail - WorkNest</title>
    <%@ include file="_head.jspf" %>
</head>
<body>
    <%@ include file="_header.jspf" %>

    <main class="container my-4">
        <div class="mb-3">
            <a href="<%= request.getContextPath() %>/admin" class="text-primary text-decoration-none">← Back to Admin Dashboard</a>
        </div>

        <!-- Task Details -->
        <div class="card mb-4">
            <div class="card-header">
                <h3 class="mb-0"><%= ((com.worknest.model.Task)request.getAttribute("task")).getTitle() %></h3>
            </div>
            <div class="card-body">
                <% com.worknest.model.Task task = (com.worknest.model.Task)request.getAttribute("task"); %>
                <p class="text-muted mb-2">
                    Assigned to: 
                    <% 
                    java.util.Set assignees = task.getAllAssignees();
                    if (assignees != null && !assignees.isEmpty()) {
                        boolean first = true;
                        for (Object assigneeObj : assignees) {
                            com.worknest.model.User assignee = (com.worknest.model.User) assigneeObj;
                            if (!first) { %>, <% }
                            if (task.getPrimaryAssignee() != null && task.getPrimaryAssignee().getId().equals(assignee.getId())) {
                                %><strong><%= assignee.getUsername() %> (Primary)</strong><%
                            } else {
                                %><%= assignee.getUsername() %><%
                            }
                            first = false;
                        }
                    } else {
                        %><span class="text-muted">Unassigned</span><%
                    }
                    %>
                </p>
                <p class="mb-3"><%= task.getDescription() %></p>
                <div class="d-flex gap-3 text-muted small mb-2">
                    <span>Start: <%= task.getStartDate() %></span>
                    <span>Due: <%= task.getDueDate() %></span>
                </div>
                <span class="badge bg-<%= task.isDelayed() ? "danger" : (task.getStatus().toString().equals("COMPLETED") ? "success" : task.getStatus().toString().equals("IN_PROGRESS") ? "warning" : "secondary") %>">
                    <%= task.isDelayed() ? "DELAYED" : task.getStatus() %>
                </span>
            </div>
        </div>

        <!-- Edit Task -->
        <div class="card mb-4">
            <div class="card-header">
                <h5 class="mb-0">Edit Task</h5>
            </div>
            <div class="card-body">
                <form method="post" action="<%= request.getContextPath() %>/admin/tasks/<%= task.getId() %>/update" class="row g-3">
                    <div class="col-md-6">
                        <label class="form-label">Title</label>
                        <input name="title" class="form-control" value="<%= task.getTitle() %>" required />
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">Status</label>
                        <select name="status" class="form-select">
                            <% 
                            com.worknest.model.TaskStatus[] statuses = (com.worknest.model.TaskStatus[])request.getAttribute("statuses");
                            for (com.worknest.model.TaskStatus s : statuses) { 
                            %>
                                <option value="<%= s %>" <%= task.getStatus().equals(s) ? "selected" : "" %>><%= s %></option>
                            <% } %>
                        </select>
                    </div>
                    <div class="col-12">
                        <label class="form-label">Description</label>
                        <textarea name="description" class="form-control" rows="3"><%= task.getDescription() %></textarea>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label">Start Date</label>
                        <input type="date" name="startDate" class="form-control" value="<%= task.getStartDate() %>" />
                    </div>
                    <div class="col-md-4">
                        <label class="form-label">Due Date</label>
                        <input type="date" name="dueDate" class="form-control" value="<%= task.getDueDate() %>" />
                    </div>
                    <div class="col-md-4">
                        <label class="form-label">Assignees</label>
                        <select name="assigneeIds" class="form-select" multiple size="3">
                            <% 
                            java.util.List users = (java.util.List) request.getAttribute("users");
                            java.util.Set currentAssignees = task.getAllAssignees();
                            if (users != null) {
                                for (Object uo : users) {
                                    com.worknest.model.User u = (com.worknest.model.User) uo; 
                                    boolean isAssigned = false;
                                    if (currentAssignees != null) {
                                        for (Object assigneeObj : currentAssignees) {
                                            com.worknest.model.User assignee = (com.worknest.model.User) assigneeObj;
                                            if (assignee.getId().equals(u.getId())) {
                                                isAssigned = true;
                                                break;
                                            }
                                        }
                                    }
                            %>
                                    <option value="<%= u.getId() %>" <%= isAssigned ? "selected" : "" %>>
                                        <%= u.getUsername() %>
                                    </option>
                            <%  }
                            } %>
                        </select>
                        <small class="form-text text-muted">Hold Ctrl/Cmd to select multiple users</small>
                    </div>
                    <div class="col-12">
                        <button type="submit" class="btn btn-primary">Save Changes</button>
                        <a href="<%= request.getContextPath() %>/admin" class="btn btn-outline-secondary">Cancel</a>
                    </div>
                </form>
            </div>
        </div>

        <!-- Manage Assignments -->
        <div class="card mb-4">
            <div class="card-header">
                <h5 class="mb-0">Manage Assignments</h5>
            </div>
            <div class="card-body">
                <div class="row g-3">
                    <!-- Add Assignee -->
                    <div class="col-md-6">
                        <h6>Add Assignee</h6>
                        <form method="post" action="<%= request.getContextPath() %>/admin/tasks/<%= task.getId() %>/assign" class="row g-2">
                            <div class="col-8">
                                <select name="userId" class="form-select" required>
                                    <option value="">Select User</option>
                                    <% 
                                    if (users != null) {
                                        for (Object uo : users) {
                                            com.worknest.model.User u = (com.worknest.model.User) uo; 
                                            boolean isAssigned = false;
                                            if (currentAssignees != null) {
                                                for (Object assigneeObj : currentAssignees) {
                                                    com.worknest.model.User assignee = (com.worknest.model.User) assigneeObj;
                                                    if (assignee.getId().equals(u.getId())) {
                                                        isAssigned = true;
                                                        break;
                                                    }
                                                }
                                            }
                                            if (!isAssigned) {
                                    %>
                                        <option value="<%= u.getId() %>"><%= u.getUsername() %></option>
                                    <%      }
                                        }
                                    } %>
                                </select>
                            </div>
                            <div class="col-4">
                                <button type="submit" class="btn btn-success w-100">Add</button>
                            </div>
                        </form>
                    </div>
                    
                    <!-- Remove Assignee -->
                    <div class="col-md-6">
                        <h6>Remove Assignee</h6>
                        <form method="post" action="<%= request.getContextPath() %>/admin/tasks/<%= task.getId() %>/unassign" class="row g-2">
                            <div class="col-8">
                                <select name="userId" class="form-select" required>
                                    <option value="">Select User</option>
                                    <% 
                                    if (currentAssignees != null) {
                                        for (Object assigneeObj : currentAssignees) {
                                            com.worknest.model.User assignee = (com.worknest.model.User) assigneeObj;
                                    %>
                                        <option value="<%= assignee.getId() %>"><%= assignee.getUsername() %></option>
                                    <%      }
                                    } %>
                                </select>
                            </div>
                            <div class="col-4">
                                <button type="submit" class="btn btn-warning w-100">Remove</button>
                            </div>
                        </form>
                    </div>
                    
                    <!-- Set Primary Assignee -->
                    <div class="col-md-6">
                        <h6>Set Primary Assignee</h6>
                        <form method="post" action="<%= request.getContextPath() %>/admin/tasks/<%= task.getId() %>/set-primary" class="row g-2">
                            <div class="col-8">
                                <select name="userId" class="form-select" required>
                                    <option value="">Select User</option>
                                    <% 
                                    if (currentAssignees != null) {
                                        for (Object assigneeObj : currentAssignees) {
                                            com.worknest.model.User assignee = (com.worknest.model.User) assigneeObj;
                                            boolean isPrimary = task.getPrimaryAssignee() != null && task.getPrimaryAssignee().getId().equals(assignee.getId());
                                    %>
                                        <option value="<%= assignee.getId() %>" <%= isPrimary ? "selected" : "" %>>
                                            <%= assignee.getUsername() %><%= isPrimary ? " (Current Primary)" : "" %>
                                        </option>
                                    <%      }
                                    } %>
                                </select>
                            </div>
                            <div class="col-4">
                                <button type="submit" class="btn btn-info w-100">Set Primary</button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>

        <!-- Delete Task -->
        <div class="card mb-4">
            <div class="card-header">
                <h5 class="mb-0 text-danger">Danger Zone</h5>
            </div>
            <div class="card-body">
                <form method="post" action="<%= request.getContextPath() %>/admin/tasks/<%= task.getId() %>/delete" onsubmit="return confirm('Delete this task permanently?')">
                    <button type="submit" class="btn btn-danger">Delete Task</button>
                </form>
            </div>
        </div>

        <!-- Comments -->
        <div class="card">
            <div class="card-header">
                <h5 class="mb-0">Comments</h5>
            </div>
            <div class="card-body">
                <% if (task.getComments() == null || task.getComments().isEmpty()) { %>
                    <p class="text-muted">No comments yet.</p>
                <% } else { %>
                    <div class="space-y-3">
                        <% for (com.worknest.model.Comment c : task.getComments()) { %>
                            <div class="p-3 bg-light rounded">
                                <div class="fw-bold"><%= c.getAuthor() != null ? c.getAuthor().getUsername() : "Unknown" %></div>
                                <div class="mt-1"><%= c.getText() %></div>
                                <small class="text-muted"><%= c.getCreatedAt() %></small>
                            </div>
                        <% } %>
                    </div>
                <% } %>
            </div>
        </div>
    </main>
</body>
</html>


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
                    Assigned to: <strong><%= task.getAssignee() != null ? task.getAssignee().getUsername() : "Unassigned" %></strong>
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
                        <label class="form-label">Assignee</label>
                        <select name="assigneeId" class="form-select">
                            <% 
                            java.util.List users = (java.util.List) request.getAttribute("users");
                            com.worknest.model.User current = task.getAssignee();
                            if (users != null) {
                                for (Object uo : users) {
                                    com.worknest.model.User u = (com.worknest.model.User) uo; 
                            %>
                                    <option value="<%= u.getId() %>" <%= (current != null && current.getId().equals(u.getId())) ? "selected" : "" %>>
                                        <%= u.getUsername() %>
                                    </option>
                            <%  }
                            } %>
                        </select>
                    </div>
                    <div class="col-12">
                        <button type="submit" class="btn btn-primary">Save Changes</button>
                        <a href="<%= request.getContextPath() %>/admin" class="btn btn-outline-secondary">Cancel</a>
                    </div>
                </form>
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


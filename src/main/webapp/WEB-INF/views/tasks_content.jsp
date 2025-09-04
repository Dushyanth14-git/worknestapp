<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<div class="container">
    <%-- Display messages --%>
    <% String errorMsg = (String) request.getSession().getAttribute("errorMessage"); 
       if (errorMsg != null) { 
    %>
        <div class="alert alert-danger" role="alert">
            <%= errorMsg %>
        </div>
        <% request.getSession().removeAttribute("errorMessage"); %>
    <% } 
    
       String successMsg = (String) request.getSession().getAttribute("successMessage");
       if (successMsg != null) { 
    %>
        <div class="alert alert-success" role="alert">
            <%= successMsg %>
        </div>
        <% request.getSession().removeAttribute("successMessage"); %>
    <% } %>
    
    <!-- Header -->
    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h2 class="mb-1">My Tasks</h2>
            <p class="text-muted mb-0">Manage your assigned tasks</p>
        </div>
        <span class="badge bg-primary">
            <%= request.getAttribute("tasks") != null ? ((java.util.List)request.getAttribute("tasks")).size() : 0 %> Tasks
        </span>
    </div>

    <% if (request.getAttribute("tasks") == null || ((java.util.List)request.getAttribute("tasks")).isEmpty()) { %>
        <div class="text-center py-5">
            <i class="bi bi-check-circle text-success" style="font-size: 4rem;"></i>
            <h4 class="mt-3 text-muted">No tasks assigned</h4>
            <p class="text-muted">You're all caught up!</p>
            <a href="<%= request.getContextPath() %>/dashboard" class="btn btn-primary">Go to Dashboard</a>
        </div>
    <% } else { %>
        <div class="space-y-4">
            <% 
            java.util.List<com.worknest.model.Task> tasks = (java.util.List<com.worknest.model.Task>)request.getAttribute("tasks");
            for (com.worknest.model.Task t : tasks) { 
            %>
                <div class="task-card">
                    <div class="d-flex justify-content-between align-items-start mb-3">
                        <div>
                            <h5 class="mb-1"><%= t.getTitle() %></h5>
                            <p class="text-muted mb-2"><%= t.getDescription() %></p>
                            <div class="d-flex gap-3 text-muted small">
                                <span>Start: <%= t.getStartDate() %></span>
                                <span>Due: <%= t.getDueDate() %></span>
                                <% if (t.isDelayed()) { %>
                                    <span class="text-danger">Delayed</span>
                                <% } %>
                            </div>
                        </div>
                        <span class="badge bg-<%= t.getStatus().toString().equals("COMPLETED") ? "success" : t.getStatus().toString().equals("IN_PROGRESS") ? "warning" : "secondary" %>">
                            <%= t.getStatus() %>
                        </span>
                    </div>
                    
                    <!-- Status Update -->
                    <form method="post" action="<%= request.getContextPath() %>/tasks/<%= t.getId() %>/status" class="d-flex gap-2 align-items-center mb-3">
                        <select name="status" class="form-select form-select-sm" style="width: auto;">
                            <% 
                            com.worknest.model.TaskStatus[] statuses = (com.worknest.model.TaskStatus[])request.getAttribute("statuses");
                            for (com.worknest.model.TaskStatus s : statuses) {
                                if (!s.toString().equals("DELAYED")) {
                            %>
                                <option value="<%= s %>" <%= t.getStatus().equals(s) ? "selected" : "" %>><%= s %></option>
                            <% 
                                }
                            } 
                            %>
                        </select>
                        <button type="submit" class="btn btn-primary btn-sm">Update</button>
                    </form>
                    
                    <!-- Task Actions -->
                    <div class="d-flex gap-2 mb-3">
                        <a href="<%= request.getContextPath() %>/tasks/<%= t.getId() %>/reassign-form" class="btn btn-outline-primary btn-sm">Reassign Task</a>
                    </div>
                    
                    <!-- Add Comment -->
                    <form method="post" action="<%= request.getContextPath() %>/tasks/<%= t.getId() %>/comments" class="d-flex gap-2 mb-3">
                        <input name="text" placeholder="Add a comment..." class="form-control form-control-sm" required />
                        <button type="submit" class="btn btn-outline-secondary btn-sm">Comment</button>
                    </form>
                    
                    <!-- Comments -->
                    <% if (t.getComments() != null && !t.getComments().isEmpty()) { %>
                        <div class="mt-3">
                            <h6 class="text-muted mb-2">Comments</h6>
                            <div class="space-y-2">
                                <% for (com.worknest.model.Comment cmt : t.getComments()) { %>
                                    <div class="p-2 bg-light rounded">
                                        <small class="text-muted"><%= cmt.getAuthor().getUsername() %> - <%= cmt.getCreatedAt() %></small>
                                        <p class="mb-0 mt-1"><%= cmt.getText() %></p>
                                    </div>
                                <% } %>
                            </div>
                        </div>
                    <% } %>
                </div>
            <% } %>
        </div>
    <% } %>
</div>

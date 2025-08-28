<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<div class="container">
    <!-- Welcome Section -->
    <div class="mb-4">
        <h2 class="mb-1">Welcome back, <%= request.getAttribute("username") %>!</h2>
        <p class="text-muted">Here's your task overview</p>
    </div>

    <!-- Statistics Cards -->
    <div class="row g-4 mb-4">
        <div class="col-md-4">
            <div class="stat-card">
                <div class="stat-icon bg-primary bg-opacity-10 text-primary">
                    <i class="bi bi-list-task"></i>
                </div>
                <h4><%= request.getAttribute("totalTasks") %></h4>
                <p class="text-muted mb-0">Total Tasks</p>
            </div>
        </div>
        <div class="col-md-4">
            <div class="stat-card">
                <div class="stat-icon bg-warning bg-opacity-10 text-warning">
                    <i class="bi bi-clock"></i>
                </div>
                <h4><%= request.getAttribute("pendingTasks") %></h4>
                <p class="text-muted mb-0">Pending</p>
            </div>
        </div>
        <div class="col-md-4">
            <div class="stat-card">
                <div class="stat-icon bg-success bg-opacity-10 text-success">
                    <i class="bi bi-check-circle"></i>
                </div>
                <h4><%= request.getAttribute("completedTasks") %></h4>
                <p class="text-muted mb-0">Completed</p>
            </div>
        </div>
    </div>

    <!-- Recent Tasks -->
    <div class="card mb-4">
        <div class="card-header">
            <h5 class="mb-0">Recent Tasks</h5>
        </div>
        <div class="card-body">
            <% if (request.getAttribute("recentTasks") != null && ((java.util.List)request.getAttribute("recentTasks")).size() > 0) { %>
                <div class="space-y-4">
                    <% 
                    java.util.List<com.worknest.model.Task> recentTasks = (java.util.List<com.worknest.model.Task>)request.getAttribute("recentTasks");
                    for (com.worknest.model.Task task : recentTasks) { 
                    %>
                        <div class="d-flex justify-content-between align-items-center p-3 border rounded">
                            <div>
                                <h6 class="mb-1"><%= task.getTitle() %></h6>
                                <p class="text-muted mb-1"><%= task.getDescription() %></p>
                                <small class="text-muted">Due: <%= task.getDueDate() %></small>
                            </div>
                            <div class="d-flex align-items-center gap-2">
                                <span class="badge bg-<%= task.getStatus().toString().equals("COMPLETED") ? "success" : task.getStatus().toString().equals("IN_PROGRESS") ? "warning" : "secondary" %>">
                                    <%= task.getStatus() %>
                                </span>
                                <a href="<%= request.getContextPath() %>/tasks" class="btn btn-sm btn-outline-primary">View</a>
                            </div>
                        </div>
                    <% } %>
                </div>
            <% } else { %>
                <div class="text-center py-4">
                    <i class="bi bi-inbox text-muted" style="font-size: 3rem;"></i>
                    <p class="text-muted mt-2">No tasks assigned yet</p>
                    <% if ("ADMIN".equals(request.getAttribute("userRole"))) { %>
                        <a href="<%= request.getContextPath() %>/admin" class="btn btn-primary">Create Tasks</a>
                    <% } %>
                </div>
            <% } %>
        </div>
    </div>

    <!-- Quick Actions -->
    <div class="card">
        <div class="card-header">
            <h5 class="mb-0">Quick Actions</h5>
        </div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <a href="<%= request.getContextPath() %>/tasks" class="btn btn-outline-primary w-100">View All Tasks</a>
                </div>
                <% if ("ADMIN".equals(request.getAttribute("userRole"))) { %>
                    <div class="col-md-4">
                        <a href="<%= request.getContextPath() %>/admin" class="btn btn-outline-secondary w-100">Admin Panel</a>
                    </div>
                <% } %>
                <div class="col-md-4">
                    <a href="<%= request.getContextPath() %>/logout" class="btn btn-outline-danger w-100">Logout</a>
                </div>
            </div>
        </div>
    </div>
</div>

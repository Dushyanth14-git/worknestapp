<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Admin Dashboard - WorkNest</title>
    <%@ include file="_head.jspf" %>
</head>
<body>
    <%@ include file="_header.jspf" %>

    <main class="container my-4">
        <!-- Header -->
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h2 class="mb-1">Admin Dashboard</h2>
                <p class="text-muted mb-0">Manage users and tasks</p>
            </div>
            <span class="badge bg-primary">Admin Access</span>
        </div>

        <!-- Task Statistics -->
        <div class="row g-4 mb-4">
            <div class="col-md-3">
                <div class="stat-card">
                    <div class="stat-icon bg-secondary bg-opacity-10 text-secondary">
                        <i class="bi bi-clock"></i>
                    </div>
                    <h4><%= ((java.util.Map)request.getAttribute("counts")).get("PENDING") != null ? ((java.util.Map)request.getAttribute("counts")).get("PENDING") : 0 %></h4>
                    <p class="text-muted mb-0">Pending</p>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stat-card">
                    <div class="stat-icon bg-warning bg-opacity-10 text-warning">
                        <i class="bi bi-arrow-clockwise"></i>
                    </div>
                    <h4><%= ((java.util.Map)request.getAttribute("counts")).get("IN_PROGRESS") != null ? ((java.util.Map)request.getAttribute("counts")).get("IN_PROGRESS") : 0 %></h4>
                    <p class="text-muted mb-0">In Progress</p>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stat-card">
                    <div class="stat-icon bg-success bg-opacity-10 text-success">
                        <i class="bi bi-check-circle"></i>
                    </div>
                    <h4><%= ((java.util.Map)request.getAttribute("counts")).get("COMPLETED") != null ? ((java.util.Map)request.getAttribute("counts")).get("COMPLETED") : 0 %></h4>
                    <p class="text-muted mb-0">Completed</p>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stat-card">
                    <div class="stat-icon bg-danger bg-opacity-10 text-danger">
                        <i class="bi bi-exclamation-triangle"></i>
                    </div>
                    <h4><%= ((java.util.Map)request.getAttribute("counts")).get("DELAYED") != null ? ((java.util.Map)request.getAttribute("counts")).get("DELAYED") : 0 %></h4>
                    <p class="text-muted mb-0">Delayed</p>
                </div>
            </div>
        </div>

        <!-- Create User -->
        <div class="card mb-4">
            <div class="card-header">
                <h5 class="mb-0">Create New User</h5>
            </div>
            <div class="card-body">
                <form method="post" action="<%= request.getContextPath() %>/admin/user/create" class="row g-3">
                    <div class="col-md-4">
                        <label class="form-label">Username</label>
                        <input name="username" class="form-control" placeholder="Enter username" required />
                    </div>
                    <div class="col-md-4">
                        <label class="form-label">Password</label>
                        <input name="password" type="password" class="form-control" placeholder="Enter password" required />
                    </div>
                    <div class="col-md-3">
                        <label class="form-label">Role</label>
                        <select name="role" class="form-select">
                            <option value="USER" selected>User</option>
                            <option value="ADMIN">Admin</option>
                        </select>
                    </div>
                    <div class="col-md-1">
                        <label class="form-label">&nbsp;</label>
                        <button type="submit" class="btn btn-primary w-100">Create</button>
                    </div>
                </form>
            </div>
        </div>

        <!-- Users List -->
        <div class="card mb-4">
            <div class="card-header">
                <h5 class="mb-0">Users</h5>
            </div>
            <div class="card-body">
                <div class="table-responsive">
                    <table class="table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Username</th>
                                <th>Role</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% 
                            java.util.List users = (java.util.List) request.getAttribute("users");
                            if (users != null) {
                                for (Object userObj : users) {
                                    com.worknest.model.User u = (com.worknest.model.User) userObj;
                            %>
                                <tr>
                                    <td><%= u.getId() %></td>
                                    <td><%= u.getUsername() %></td>
                                    <td>
                                        <span class="badge bg-<%= "ADMIN".equals(u.getRole().name()) ? "primary" : "secondary" %>"><%= u.getRole() %></span>
                                    </td>
                                    <td>
                                        <form method="post" action="<%= request.getContextPath() %>/admin/user/delete" style="display:inline" onsubmit="return confirm('Delete this user?')">
                                            <input type="hidden" name="id" value="<%= u.getId() %>"/>
                                            <button type="submit" class="btn btn-outline-danger btn-sm">Delete</button>
                                        </form>
                                    </td>
                                </tr>
                            <%
                                }
                            }
                            %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Create Task -->
        <div class="card mb-4">
            <div class="card-header">
                <h5 class="mb-0">Create Task</h5>
            </div>
            <div class="card-body">
                <form method="post" action="<%= request.getContextPath() %>/admin/task/create" class="row g-3">
                    <div class="col-md-3">
                        <label class="form-label">Title</label>
                        <input class="form-control" name="title" placeholder="Task title" required />
                    </div>
                    <div class="col-md-3">
                        <label class="form-label">Description</label>
                        <input class="form-control" name="description" placeholder="Description" />
                    </div>
                    <div class="col-md-2">
                        <label class="form-label">Start Date</label>
                        <input class="form-control" name="startDate" type="date" />
                    </div>
                    <div class="col-md-2">
                        <label class="form-label">Due Date</label>
                        <input class="form-control" name="dueDate" type="date" />
                    </div>
                    <div class="col-md-2">
                        <label class="form-label">Assignees</label>
                        <select class="form-select" name="assigneeIds" multiple size="3">
                            <% 
                            java.util.List usersForSelect = (java.util.List) request.getAttribute("users");
                            if (usersForSelect != null) {
                                for (Object userObj : usersForSelect) {
                                    com.worknest.model.User u2 = (com.worknest.model.User) userObj;
                            %>
                                <option value="<%= u2.getId() %>"><%= u2.getUsername() %></option>
                            <%
                                }
                            }
                            %>
                        </select>
                        <small class="form-text text-muted">Hold Ctrl/Cmd to select multiple users</small>
                    </div>
                    <div class="col-12">
                        <button class="btn btn-primary" type="submit">Create Task</button>
                    </div>
                </form>
            </div>
        </div>

        <!-- All Tasks -->
        <div class="card mb-4">
            <div class="card-header d-flex justify-content-between align-items-center">
                <h5 class="mb-0">All Tasks</h5>
                <form method="post" action="<%= request.getContextPath() %>/admin/tasks/clear" style="display:inline" onsubmit="return confirm('Clear all tasks? This cannot be undone.')">
                    <button type="submit" class="btn btn-outline-danger btn-sm">Clear All</button>
                </form>
            </div>
            <div class="card-body">
                <div class="table-responsive">
                    <table class="table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Title</th>
                                <th>Assignee</th>
                                <th>Status</th>
                                <th>Start</th>
                                <th>Due</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% 
                            java.util.List allTasks = (java.util.List) request.getAttribute("allTasks");
                            if (allTasks != null) {
                                for (Object taskObj : allTasks) {
                                    com.worknest.model.Task t = (com.worknest.model.Task) taskObj;
                            %>
                                <tr>
                                    <td><%= t.getId() %></td>
                                    <td><%= t.getTitle() %></td>
                                    <td>
                                        <% 
                                        java.util.Set assignees = t.getAllAssignees();
                                        if (assignees != null && !assignees.isEmpty()) {
                                            boolean first = true;
                                            for (Object assigneeObj : assignees) {
                                                com.worknest.model.User assignee = (com.worknest.model.User) assigneeObj;
                                                if (!first) { %>, <% }
                                                if (t.getPrimaryAssignee() != null && t.getPrimaryAssignee().getId().equals(assignee.getId())) {
                                                    %><strong><%= assignee.getUsername() %></strong><%
                                                } else {
                                                    %><%= assignee.getUsername() %><%
                                                }
                                                first = false;
                                            }
                                        } else {
                                            %><span class="text-muted">-</span><%
                                        }
                                        %>
                                    </td>
                                    <td>
                                        <span class="badge bg-<%= t.isDelayed() ? "danger" : (t.getStatus().toString().equals("COMPLETED") ? "success" : t.getStatus().toString().equals("IN_PROGRESS") ? "warning" : "secondary") %>">
                                            <%= t.isDelayed() ? "DELAYED" : t.getStatus() %>
                                        </span>
                                    </td>
                                    <td><%= t.getStartDate() %></td>
                                    <td><%= t.getDueDate() %></td>
                                    <td>
                                        <a href="<%= request.getContextPath() %>/admin/tasks/<%= t.getId() %>" class="btn btn-outline-primary btn-sm">View</a>
                                    </td>
                                </tr>
                            <%
                                }
                            }
                            %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </main>
</body>
</html>


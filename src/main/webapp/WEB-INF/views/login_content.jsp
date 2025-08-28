<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<div class="container">
    <div class="row justify-content-center">
        <div class="col-md-6 col-lg-4">
            <div class="card">
                <div class="card-body p-4">
                    <div class="text-center mb-4">
                        <i class="bi bi-check2-square text-primary" style="font-size: 2.5rem;"></i>
                        <h3 class="mt-3 mb-1">Welcome Back</h3>
                        <p class="text-muted">Sign in to continue</p>
                    </div>
                    
                    <% if (request.getAttribute("error") != null) { %>
                        <div class="alert alert-danger" role="alert">
                            <%= request.getAttribute("error") %>
                        </div>
                    <% } %>
                    <% if (request.getAttribute("success") != null) { %>
                        <div class="alert alert-success" role="alert">
                            <%= request.getAttribute("success") %>
                        </div>
                    <% } %>
                    
                    <form method="post" action="<%= request.getContextPath() %>/login" class="space-y-4">
                        <div class="mb-3">
                            <label class="form-label">Username</label>
                            <input class="form-control" type="text" name="username" placeholder="Enter username" required />
                        </div>
                        <div class="mb-4">
                            <label class="form-label">Password</label>
                            <input class="form-control" type="password" name="password" placeholder="Enter password" required />
                        </div>
                        <button class="btn btn-primary w-100" type="submit">Sign In</button>
                    </form>
                    
                    <div class="text-center mt-4">
                        <p class="text-muted">Don't have an account? 
                            <a href="<%= request.getContextPath() %>/register" class="text-primary text-decoration-none">Sign up</a>
                        </p>
                    </div>
                    
                    <hr>
                    
                    <div class="text-center">
                        <small class="text-muted">
                            <strong>Demo:</strong> admin/admin or user/user<br>
                            <a href="<%= request.getContextPath() %>/create-demo-users" class="text-primary text-decoration-none">Reset demo users</a>
                        </small>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

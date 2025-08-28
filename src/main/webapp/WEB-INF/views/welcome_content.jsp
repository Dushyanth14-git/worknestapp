<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<div class="container">
    <!-- Hero Section -->
    <div class="hero-section text-center">
        <div class="container">
            <h1 class="display-4 fw-bold mb-4">Simple Task Management</h1>
            <p class="lead mb-4">Organize your work, track progress, and get things done.</p>
            <div class="d-flex gap-3 justify-content-center">
                <a href="<%= request.getContextPath() %>/login" class="btn btn-light btn-lg">Get Started</a>
                <a href="<%= request.getContextPath() %>/register" class="btn btn-outline-light btn-lg">Sign Up</a>
            </div>
        </div>
    </div>

    <!-- Features -->
    <div class="row g-4 mb-5">
        <div class="col-md-4">
            <div class="text-center">
                <div class="stat-icon bg-primary bg-opacity-10 text-primary mb-3">
                    <i class="bi bi-check2-square"></i>
                </div>
                <h5>Task Management</h5>
                <p class="text-muted">Create and organize tasks with ease</p>
            </div>
        </div>
        <div class="col-md-4">
            <div class="text-center">
                <div class="stat-icon bg-success bg-opacity-10 text-success mb-3">
                    <i class="bi bi-people"></i>
                </div>
                <h5>Team Collaboration</h5>
                <p class="text-muted">Work together with comments and updates</p>
            </div>
        </div>
        <div class="col-md-4">
            <div class="text-center">
                <div class="stat-icon bg-warning bg-opacity-10 text-warning mb-3">
                    <i class="bi bi-graph-up"></i>
                </div>
                <h5>Progress Tracking</h5>
                <p class="text-muted">Monitor status and deadlines</p>
            </div>
        </div>
    </div>

    <!-- Demo Info -->
    <div class="card">
        <div class="card-body text-center">
            <h5 class="mb-3">Try the Demo</h5>
            <p class="text-muted mb-3">Use these accounts to explore WorkNest:</p>
            <div class="row">
                <div class="col-md-6">
                    <strong>Admin:</strong> admin / admin
                </div>
                <div class="col-md-6">
                    <strong>User:</strong> user / user
                </div>
            </div>
        </div>
    </div>
</div>

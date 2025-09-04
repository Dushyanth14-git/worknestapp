<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Reassign Task - WorkNest</title>
    <link rel="stylesheet" href="<c:url value='/resources/style.css'/>">
    <style>
        .reassign-container {
            max-width: 800px;
            margin: 0 auto;
            padding: 20px;
        }
        .task-details {
            background-color: #f5f5f5;
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 20px;
        }
        .reassign-options {
            display: flex;
            gap: 20px;
            margin-bottom: 20px;
        }
        .reassign-option {
            flex: 1;
            background-color: #fff;
            padding: 15px;
            border-radius: 5px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
        .user-list {
            max-height: 300px;
            overflow-y: auto;
        }
        .user-item {
            padding: 8px;
            border-bottom: 1px solid #eee;
            display: flex;
            align-items: center;
        }
        .user-item:last-child {
            border-bottom: none;
        }
        .user-item input[type="checkbox"] {
            margin-right: 10px;
        }
        .primary-assignee {
            font-weight: bold;
            color: #4CAF50;
        }
        .action-buttons {
            display: flex;
            justify-content: flex-end;
            gap: 10px;
        }
        .action-buttons button {
            padding: 8px 16px;
        }
    </style>
</head>
<body>
    <div class="container">
        <header>
            <h1>WorkNest</h1>
            <nav>
                <ul>
                    <li><a href="<c:url value='/dashboard'/>">Dashboard</a></li>
                    <li><a href="<c:url value='/tasks'/>">Tasks</a></li>
                    <li><a href="<c:url value='/logout'/>">Logout</a></li>
                </ul>
            </nav>
        </header>
        
        <main class="reassign-container">
            <h2>Reassign Task</h2>
            
            <c:if test="${not empty errorMessage}">
                <div class="error-message">${errorMessage}</div>
            </c:if>
            <c:if test="${not empty successMessage}">
                <div class="success-message">${successMessage}</div>
            </c:if>
            
            <div class="task-details">
                <h3>${task.title}</h3>
                <p>${task.description}</p>
                <p><strong>Status:</strong> ${task.status}</p>
                <p><strong>Due Date:</strong> <fmt:formatDate value="${task.dueDate}" pattern="MMM dd, yyyy"/></p>
            </div>
            
            <div class="reassign-options">
                <div class="reassign-option">
                    <h3>Single User Reassignment</h3>
                    <form action="<c:url value='/tasks/${task.id}/reassign'/>" method="post">
                        <div class="form-group">
                            <label for="fromUserId">From User:</label>
                            <select id="fromUserId" name="fromUserId" required>
                                <c:forEach items="${currentAssignees}" var="assignee">
                                    <option value="${assignee.id}">${assignee.username} ${assignee.isPrimaryAssignee ? '(Primary)' : ''}</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="toUserId">To User:</label>
                            <select id="toUserId" name="toUserId" required>
                                <c:forEach items="${allUsers}" var="user">
                                    <option value="${user.id}">${user.username}</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="action-buttons">
                            <button type="submit" class="btn-primary">Reassign</button>
                        </div>
                    </form>
                </div>
                
                <div class="reassign-option">
                    <h3>Team Reassignment</h3>
                    <form action="<c:url value='/tasks/${task.id}/reassign-team'/>" method="post">
                        <div class="form-group">
                            <label>Select Team Members:</label>
                            <div class="user-list">
                                <c:forEach items="${allUsers}" var="user">
                                    <div class="user-item">
                                        <input type="checkbox" name="teamMemberIds" value="${user.id}" id="user-${user.id}">
                                        <label for="user-${user.id}">${user.username}</label>
                                    </div>
                                </c:forEach>
                            </div>
                            <p class="note">Note: The first selected user will become the primary assignee.</p>
                        </div>
                        <div class="action-buttons">
                            <button type="submit" class="btn-primary">Reassign to Team</button>
                        </div>
                    </form>
                </div>
            </div>
            
            <div class="action-buttons">
                <a href="<c:url value='/tasks'/>" class="btn-secondary">Cancel</a>
            </div>
        </main>
        
        <footer>
            <p>&copy; 2023 WorkNest. All rights reserved.</p>
        </footer>
    </div>
</body>
</html>
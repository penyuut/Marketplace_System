<%-- 
    Document   : home
    Created on : Nov 24, 2025, 11:29:24 PM
    Author     : USER
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>


<%
    // Get session if exists, do not create new
    HttpSession session = request.getSession(false);

    // If no session OR no studentID, redirect to login page
    if (session == null || session.getAttribute("studentID") == null) {
        response.sendRedirect("login.html");
        return; // stop this page from continuing
    }

    String studentName = (String) session.getAttribute("studentName");
%>

<!DOCTYPE html>
<html>
<head>
    <title>Student Dashboard</title>
    <style>
        body { font-family: Arial; background: #f7f7f7; padding: 40px; }
        .container {
            background: #fff; padding: 20px;
            width: 500px; margin: auto;
            border-radius: 8px; box-shadow: 0 0 10px #ccc;
        }
        a.logout {
            background: #ff4c4c; 
            color: white; 
            padding: 10px 20px; 
            text-decoration: none;
            border-radius: 5px;
        }
        a.logout:hover {
            background: #cc0000;
        }
    </style>
</head>
<body>

<div class="container">
    <h2>Welcome, <%= studentName %>!</h2>
    <p>You are now logged in to the Campus Marketplace system.</p>

    <br><br>
    <a class="logout" href="LogoutServlet">Logout</a>
</div>

</body>
</html>

